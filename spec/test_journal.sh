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
grep -q warning "$file"
emit err "$(awk 'BEGIN{for(i=0;i<960;i++)printf "x"}')"
emit err rotated
[ -s "$file.1" ] && grep -q rotated "$file" || exit 1
[ "$(wc -c < "$file.1")" -le 1024 ]
case "$(ls -ldn "$file")" in
    '-rw------- '*) ;;
    *) exit 1 ;;
esac
mv "$file" "$work/saved"
ln -s "$work/missing" "$file"
emit err private
[ ! -e "$work/missing" ]
echo '{"xkeen":{"logging":{"mode":"bogus"}}}' > "$cfg"
emit err private
echo '{"xkeen":' > "$cfg"
emit err private
[ "$(wc -l < "$work/sys")" -eq 1 ]
echo "OK: syslog, off, JSONC, filtering, rotation, permissions, symlink, invalid input"
