#!/bin/sh
set -eu
root=${ROOT:-/repo}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
xkeen_rundir=$work
xkeen_config=$work/config
table_id=111
table_mark=0x111
eval "$(sed -n '/^_renew_clients() {/,/^proxy_start() {/p' "$root/scripts/_xkeen/02_install/07_install_register/04_register_init.sh" | sed '$d')"
_xkeen_cached_json() { cat "$xkeen_config"; }
ip() {
    case "$*" in
        'link show dev br0') return 0 ;;
        '-4 rule show') cat "$work/rules" ;;
        '-4 rule add pref 1149 from 192.168.1.253 iif br0 blackhole')
            echo '1149: from 192.168.1.253 iif br0 blackhole' >> "$work/rules" ;;
        '-4 rule del pref 1149 from 192.168.1.253 iif br0 blackhole')
            grep -v '192.168.1.253' "$work/rules" > "$work/out" && mv "$work/out" "$work/rules" ;;
        *) echo "unexpected: $*" >&2; return 1 ;;
    esac
}
printf '%s\n' '0: from all lookup local' '1149: from all fwmark 0x111 lookup 111' '1150: from all lookup main' > "$work/rules"
echo '{}' > "$xkeen_config"
_renew_sync start
[ ! -e "$work/renew.clients" ]
config() {
    printf '{"xkeen":{"strict_killswitch":{"enabled":true,"interface":"br0","protected_clients":["%s"]}}}\n' "$1" > "$xkeen_config"
}
for bad in 0.0.0.0 192.168.01.1 192.168.1.256 1.2.3 '1.2.3.4/0' '1.2.3.4 dev lo'; do
    config "$bad"
    if _renew_sync start 2>/dev/null; then exit 1; fi
done
config 192.168.1.253
_renew_sync start
_renew_sync start
[ "$(grep -c blackhole "$work/rules")" = 1 ]
echo '200: from all lookup 200' >> "$work/rules"
if _renew_sync start; then exit 1; fi
[ "$(grep -c blackhole "$work/rules")" = 1 ]
_renew_sync stop
[ ! -f "$work/renew.clients" ]
! grep -q blackhole "$work/rules" || exit 1
grep -q '200: from all lookup 200' "$work/rules"
echo "OK: opt-in, validation, repeated start, conflict, scoped stop"
