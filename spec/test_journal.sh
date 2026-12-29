#!/bin/sh
# Run as root on Entware to check the actual file owner and modes.
set -eu
root=${ROOT:-/repo}
. "$root/scripts/_xkeen/01_info/09_info_journal.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cfg=$work/config
dir=$work/log
file=$dir/service.log
logger() { echo "$*" >> "$work/sys"; }
emit() { _xkeen_journal "$cfg" "$dir" XKeen "$1" "$2"; }
emit notice default
grep -q 'notice -t XKeen default' "$work/sys"
echo '{"xkeen":{"logging":{"mode":"off"}}}' > "$cfg"
emit err private
[ ! -e "$dir" ]
echo '{"xkeen":{/* JSONC */"logging":{"mode":"file","level":"warn","max_kb":1}}}' > "$cfg"
emit notice skipped
[ ! -e "$dir" ]
emit warn warning
grep -Fq '[warn] [XKeen] warning' "$file"
# Embedded newlines must be flattened into a single log line
emit err "line1
line2"
grep -Fq '[err] [XKeen] line1 line2' "$file"
# Contended lock released quickly must succeed via retry instead of dropping
mkdir "$dir/.writer"
(usleep 80000 2>/dev/null || :; rmdir "$dir/.writer") &
emit err after_lock_retry
wait
grep -Fq '[err] [XKeen] after_lock_retry' "$file"
[ ! -d "$dir/.writer" ]
emit err "$(awk 'BEGIN{for(i=0;i<960;i++)printf "x"}')"
emit err rotated
[ -s "$file.1" ] && grep -Fq '[err] [XKeen] rotated' "$file" || exit 1
[ "$(wc -c < "$file.1")" -le 1024 ]
case "$(ls -ldn "$file")" in
    '-rw------- '*) ;;
    *) exit 1 ;;
esac
mv "$file" "$work/saved"
ln -s "$work/missing" "$file"
emit err symlink_no_syslog
[ ! -e "$work/missing" ]
! grep -q 'symlink_no_syslog' "$work/sys"
# Existing 0755 root-owned directory must be tightened to 0700 and written to
d755=$work/log755
mkdir -m 755 "$d755"
_xkeen_journal "$cfg" "$d755" XKeen err dir_755_ok
grep -Fq '[err] [XKeen] dir_755_ok' "$d755/service.log"
case "$(ls -ldn "$d755")" in
    'drwx------ '*) ;;
    *) exit 1 ;;
esac
echo '{"xkeen":{"logging":{"mode":"bogus"}}}' > "$cfg"
emit err fallback_bogus
echo '{"xkeen":' > "$cfg"
emit err fallback_broken
[ "$(wc -l < "$work/sys")" -eq 3 ]
grep -q 'err -t XKeen fallback_bogus' "$work/sys"
grep -q 'err -t XKeen fallback_broken' "$work/sys"
echo "OK: syslog, off, JSONC, filtering, tag, newlines, stale lock, rotation, permissions, 0755 dir, symlink, no syslog leak, invalid input fallback"
