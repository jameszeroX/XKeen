#!/bin/sh
set -eu
src="${ROOT:-/repo}/scripts/_xkeen/02_install/07_install_register/04_register_init.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
xkeen_config=$work/config
for fn in strip_json_comments _xkeen_cached_json _renew_clients; do
    eval "$(sed -n "/^$fn() {/,/^}/p" "$src")"
done
_xkeen_json_cache_set=1
_xkeen_json_cache='{"xkeen":{}}'
printf '%s\n' "$_xkeen_json_cache" > "$xkeen_config"
(
    jq(){ touch "$work/unexpected"; return 1; }
    [ -z "$(_renew_clients)" ]
    [ ! -e "$work/unexpected" ]
)
for entry in '"strict_killswitch":{"enabled":true,"interface":"br0","protected_clients":["192.0.2.3"]}' '"strict_killswitc\u0068":{"enabled":true,"interface":"br0","protected_clients":["192.0.2.3"]}'; do
    _xkeen_json_cache=$(printf '{"xkeen":{%s}}' "$entry")
    printf '%s\n' "$_xkeen_json_cache" > "$xkeen_config"
    [ "$(_renew_clients)" = "192.0.2.3 br0" ]
done
_xkeen_json_cache_set=0
_xkeen_json_cache=""
[ "$(_renew_clients)" = "192.0.2.3 br0" ]
_xkeen_json_cache_set=1
_xkeen_json_cache='{"xkeen":{"strict_killswitch":{"enabled":true}}}'
if _renew_clients 2>/dev/null; then exit 1; fi

_xkeen_cache_dir=$work
ip(){ echo "$route"; }
route=A
sed -n '/^    _xkeen_cache_key() {/,/^    if .*_xkeen_cur_wan.*_xkeen_rules_intact; then/p' "$src" | sed '$d' > "$work/cache"
renew_clients=client
. "$work/cache"
_xkeen_cache_key > "$work/key"
_xkeen_cache_ready
route=B
if _xkeen_cache_ready; then exit 1; fi
renew_clients=""
_xkeen_cache_key > "$work/key"
. "$work/cache"
_xkeen_cache_ready
echo mismatch > "$work/key"
. "$work/cache"
if _xkeen_cache_ready; then exit 1; fi
echo 'OK: optional settings and static/dynamic cache keys'
