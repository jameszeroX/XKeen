#!/bin/sh
set -eu
src="${ROOT:-/repo}/scripts/_xkeen/02_install/07_install_register/04_register_init.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
xkeen_config=$work/config
for fn in strip_json_comments _xkeen_cached_json _apply_core_env; do
    eval "$(sed -n "/^$fn() {/,/^}/p" "$src")"
done
_xkeen_json_cache_set=1
_xkeen_json_cache='{"xkeen":{}}'
printf '%s\n' "$_xkeen_json_cache" > "$xkeen_config"
(
    jq(){ touch "$work/unexpected"; return 1; }
    _apply_core_env
    [ ! -e "$work/unexpected" ]
)
for entry in '"core":{"env":{"CHECK_ENV":"ok"}}' '"core":{"en\u0076":{"CHECK_ENV":"ok"}}'; do
    _xkeen_json_cache=$(printf '{"xkeen":{%s}}' "$entry")
    printf '%s\n' "$_xkeen_json_cache" > "$xkeen_config"
    ( _apply_core_env; test "$CHECK_ENV" = ok )
done
_xkeen_json_cache_set=0
_xkeen_json_cache=""
( _apply_core_env; test "$CHECK_ENV" = ok )
