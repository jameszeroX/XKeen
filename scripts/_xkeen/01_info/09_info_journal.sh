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

_journal_acquire_lock() {
    local lock="$1" attempt=0
    while [ "$attempt" -lt 4 ]; do
        if mkdir "$lock" 2>/dev/null; then
            return 0
        fi
        attempt=$((attempt + 1))
        if [ "$attempt" -eq 2 ] && [ -d "$lock" ] && [ ! -L "$lock" ]; then
            if [ -n "$(find "$lock" -prune -mmin +1 2>/dev/null)" ]; then
                rmdir "$lock" 2>/dev/null || :
                continue
            fi
        fi
        usleep 50000 2>/dev/null || :
    done
    return 1
}

_journal_write() (
    umask 077
    dir=$1
    limit=$2
    level=$3
    tag=$4
    msg=$5
    [ ! -L "$dir" ] || exit 1
    [ -d "$dir" ] || mkdir -m 700 "$dir" || exit 1
    meta=$(ls -ldn "$dir") || exit 1
    printf '%s\n' "$meta" | awk '$1=="drwx------" && $3==0 {ok=1} END {exit !ok}' || {
        printf '%s\n' "$meta" | awk '$1~/^d/ && $3==0 {ok=1} END {exit !ok}' && chmod 700 "$dir" || exit 1
    }
    file="$dir/service.log"
    # Serialize rotation and append. A busy journal must not stall NDM.
    lock="$dir/.writer"
    # Keep the service lock on tmpfs so a power cut cannot disable logging.
    if [ "$dir" = /opt/var/log/xkeen ] && [ -d /tmp/.xkeen ] && [ ! -L /tmp/.xkeen ]; then
        lock=/tmp/.xkeen/journal.writer
    fi
    _journal_acquire_lock "$lock" || exit 1
    trap 'rmdir "$lock"' EXIT
    trap 'exit 1' HUP INT TERM
    for target in "$file" "$file.1"; do
        [ ! -L "$target" ] || exit 1
        if [ -e "$target" ]; then
            [ -f "$target" ] || exit 1
            meta=$(ls -ldn "$target") || exit 1
            printf '%s\n' "$meta" | awk '$1=="-rw-------" && $2==1 && $3==0 {ok=1} END {exit !ok}' || exit 1
        fi
    done
    LC_ALL=C
    export LC_ALL
    clean_tag=$(printf '%s' "$tag" | tr '\r\n' '  ')
    clean_msg=$(printf '%s' "$msg" | tr '\r\n' '  ')
    line="$(date '+%Y-%m-%dT%H:%M:%S%z') [$level] [$clean_tag] $clean_msg"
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

_journal_read_opts() {
    local config="$1" stamp=""
    if [ ! -e "$config" ] && [ ! -L "$config" ]; then
        _xkeen_journal_cache_key=""
        _xkeen_journal_cache_opts="syslog notice 1024"
        return 0
    fi
    [ -f "$config" ] && [ -r "$config" ] || return 1
    stamp=$(stat -t "$config" 2>/dev/null || :)
    if [ -n "$stamp" ] && [ "${_xkeen_journal_cache_key:-}" = "$config:$stamp" ] && [ -n "${_xkeen_journal_cache_opts:-}" ]; then
        return 0
    fi
    _xkeen_journal_cache_opts=$(_journal_strip "$config" | jq -ser '
        if length != 1 then error("invalid config") else .[0].xkeen end |
        if type != "object" or (has("logging") | not) or (.logging | type != "object") then {} else .logging end |
        (.mode as $m | if ($m=="file" or $m=="off" or $m=="syslog") then $m else "syslog" end) as $mode |
        (.level as $l | if ($l=="notice" or $l=="warn" or $l=="err") then $l else "notice" end) as $level |
        (.max_kb as $k | if ($k|type=="number" and .>=1 and .<=10240 and floor==.) then $k else 1024 end) as $max_kb |
        "\($mode) \($level) \($max_kb)"
    ' 2>/dev/null) || _xkeen_journal_cache_opts="syslog notice 1024"
    _xkeen_journal_cache_key="${stamp:+$config:$stamp}"
    return 0
}

_xkeen_journal() {
    local config="$1" dir="$2" tag="$3" level="$4" msg="$5"
    _journal_read_opts "$config" || return 0
    # Values above are drawn from a fixed vocabulary and a bounded integer.
    # shellcheck disable=SC2086
    set -- $_xkeen_journal_cache_opts
    case "$2:$level" in
        err:err|warn:warn|warn:err|notice:*) ;;
        *) return 0 ;;
    esac
    case "$1" in
        syslog) logger -p "$level" -t "$tag" "$msg" || : ;;
        file) _journal_write "$dir" "$(($3 * 1024))" "$level" "$tag" "$msg" 2>/dev/null || logger -p "$level" -t "$tag" "$msg" || : ;;
    esac
}
