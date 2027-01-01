#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -f "$tmp/cli" "$tmp/log"; rmdir "$tmp"' EXIT
export log="$tmp/log"
cat > "$tmp/cli" <<'EOF'
ipset() { echo "$*" >> "$log"; }
iptables() {
    case "$*" in
        *" -S") [ "$mode" != read_error ] || return 1
            if [ "$mode" != absent ]; then echo '-N xkeen'; fi ;;
        *" -C "*) return 1 ;;
        *" -I "*) [ "$mode" != insert_error ] || [ "${11}" != dst ] || return 1 ;;
        *) return 1 ;;
    esac
}
xkeen_rc=0
while [ "$#" -gt 0 ]; do
    case "$1" in
EOF
sed -n '/^        -temp-bypass)/,/^        ;;$/p' scripts/xkeen >> "$tmp/cli"
cat >> "$tmp/cli" <<'EOF'
    esac
    shift
done
exit "$xkeen_rc"
EOF
export mode=ok
run() {
    : > "$log"
    sh "$tmp/cli" -temp-bypass add 192.0.2.1 "$@" >/dev/null
}
for t in '' 0 00 -1 1s 2147484; do
    if run "$t"; then exit 1; fi
    [ ! -s "$log" ]
done
for mode in absent read_error insert_error; do
    if run 30 || grep -q '^add ' "$log"; then exit 1; fi
done
mode=ok
run
grep -q 'timeout 900 -exist' "$log"
run 2147483
grep -q 'timeout 2147483 -exist' "$log"
echo 'temp-bypass OK'
