# Shared by S05xkeen, generated proxy.sh and the balancer. No CLI imports
# in NDM hooks. Keep JSONC parsing in sync with 01_info_common.sh.
_journal_strip() {
    awk '
    {
        line = ""; i = 1; n = length($0); instr = 0; esc = 0
        while (i <= n) {
            c = substr($0, i, 1)
            if (inblk) {
                if (c == "*" && substr($0, i + 1, 1) == "/") { inblk = 0; i += 2 } else i++
                continue
            }
            if (instr) {
                line = line c
                if (esc) esc = 0
                else if (c == "\\") esc = 1
                else if (c == "\"") instr = 0
                i++
                continue
            }
            if (c == "\"") { instr = 1; line = line c; i++; continue }
            if (c == "/" && substr($0, i + 1, 1) == "*") { inblk = 1; i += 2; continue }
            if (c == "/" && substr($0, i + 1, 1) == "/") break
            line = line c; i++
        }
        print line
    }' "$@"
}

_journal_write() (
    umask 077
    dir=$1
    limit=$2
    level=$3
    shift 3
    [ ! -L "$dir" ] || exit 1
    [ -d "$dir" ] || mkdir -m 700 "$dir" || exit 1
    meta=$(ls -ldn "$dir") || exit 1
    printf '%s\n' "$meta" | awk '$1=="drwx------" && $3==0 {ok=1} END {exit !ok}' || exit 1
    file="$dir/service.log"
    # Serialize rotation and append. A busy journal must not stall NDM.
    lock="$dir/.writer"
    # Keep the service lock on tmpfs so a power cut cannot disable logging.
    if [ "$dir" = /opt/var/log/xkeen ] && [ -d /tmp/.xkeen ] && [ ! -L /tmp/.xkeen ]; then
        lock=/tmp/.xkeen/journal.writer
    fi
    mkdir "$lock" || exit 1
    trap 'rmdir "$lock"' EXIT
    trap 'exit 1' HUP INT TERM
    for target in "$file" "$file.1"; do
        [ ! -L "$target" ] || exit 1
        if [ -e "$target" ]; then
            [ -f "$target" ] || exit 1
            ls -ldn "$target" | awk '$1=="-rw-------" && $2==1 && $3==0 {ok=1} END {exit !ok}' || exit 1
        fi
    done
    LC_ALL=C
    export LC_ALL
    line="$(date '+%Y-%m-%dT%H:%M:%S%z') [$level] $1"
    bytes=$(printf '%s\n' "$line" | wc -c)
    [ "$bytes" -le "$limit" ] || exit 1
    if [ -f "$file" ]; then
        size=$(wc -c < "$file") || exit 1
        if [ "$((size + bytes))" -gt "$limit" ]; then
            mv -f "$file" "$file.1" || exit 1
        fi
    fi
    printf '%s\n' "$line" >> "$file"
)

_xkeen_journal() {
    local config="$1" dir="$2" tag="$3" level="$4" msg="$5" opts
    opts="syslog notice 1024"
    if [ -e "$config" ] || [ -L "$config" ]; then
        [ -f "$config" ] && [ -r "$config" ] || return 0
        opts=$(_journal_strip "$config" | jq -ser '
            if length != 1 then error("invalid config") else .[0].xkeen end |
            if . == null or (has("logging") | not) then {} else .logging end |
            if type != "object" then error("invalid logging") else . end |
            (if has("mode") then .mode else "syslog" end) as $m |
            (if has("level") then .level else "notice" end) as $l |
            (if has("max_kb") then .max_kb else 1024 end) as $k |
            if ($m=="file" or $m=="off" or $m=="syslog") and
               ($l=="notice" or $l=="warn" or $l=="err") and
               ($k|type=="number" and .>=1 and .<=10240 and floor==.)
            then "\($m) \($l) \($k)" else error("invalid logging") end
        ' 2>/dev/null) || return 0
    fi
    # Values above are drawn from a fixed vocabulary and a bounded integer.
    set -- $opts
    case "$2:$level" in
        err:err|warn:warn|warn:err|notice:*) ;;
        *) return 0 ;;
    esac
    case "$1" in
        syslog) logger -p "$level" -t "$tag" "$msg" || : ;;
        file) _journal_write "$dir" "$(($3 * 1024))" "$level" "$msg" 2>/dev/null || : ;;
    esac
}
