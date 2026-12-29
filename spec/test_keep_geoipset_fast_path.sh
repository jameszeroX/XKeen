#!/bin/sh
set -eu
src="${ROOT:-/repo}/scripts/_xkeen/02_install/07_install_register/04_register_init.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
xkeen_config=$work/config
for fn in strip_json_comments _xkeen_cached_json _keep_geoipset_flag; do
    eval "$(sed -n "/^$fn() {/,/^}/p" "$src")"
done
_xkeen_json_cache_set=1
_xkeen_json_cache='{"xkeen":{}}'
printf '%s\n' "$_xkeen_json_cache" > "$xkeen_config"
(
    jq(){ touch "$work/unexpected"; return 1; }
    [ "$(_keep_geoipset_flag)" = 1 ]
    [ ! -e "$work/unexpected" ]
)
for entry in '"keep_geoipset":false' '"keep_geoipse\u0074":false'; do
    _xkeen_json_cache=$(printf '{"xkeen":{%s}}' "$entry")
    printf '%s\n' "$_xkeen_json_cache" > "$xkeen_config"
    [ "$(_keep_geoipset_flag)" = 0 ]
done
_xkeen_json_cache_set=0
_xkeen_json_cache=""
[ "$(_keep_geoipset_flag)" = 0 ]
