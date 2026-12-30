#!/bin/sh
set -eu
root=${ROOT:-/repo}
src="$root/scripts/_xkeen/02_install/07_install_register/04_register_init.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# --- xkeen.fakeip_redirect из xkeen.json ----------------------------------
for fn in strip_json_comments _xkeen_cached_json _is_valid_policy_name _apply_policy_name_raw load_json_settings; do
    eval "$(sed -n "/^$fn() {/,/^}/p" "$src")"
done
log_router() { :; }
xkeen_config="$work/xkeen.json"
xkeen_rundir="$work"
name_policy=xkeen
name_policy_full=xkeen_full
_xkeen_json_cache_set=0
_xkeen_json_cache=""

check_cfg() {
    printf '%s\n' "$1" > "$xkeen_config"
    _xkeen_json_cache=$(strip_json_comments "$xkeen_config")
    _xkeen_json_cache_set=1
    load_json_settings
    [ "$fakeip_redirect" = "$2" ] || {
        echo "FAIL fakeip_redirect: expected $2, got $fakeip_redirect for $1" >&2
        exit 1
    }
}

check_cfg '{"xkeen":{"fakeip_redirect":true}}' on
check_cfg '{"xkeen":{"fakeip_redirect":false}}' off
check_cfg '{"xkeen":{"fakeip_redirect":"on"}}' on
check_cfg '{"xkeen":{"fakeip_redirect":"ON"}}' on
check_cfg '{"xkeen":{}}' off
check_cfg '{"xkeen":{"fakeip_redirect":null}}' off
check_cfg '{"xkeen":{"fakeip_redirect":"off"}}' off

# --- генерация правил в netfilter-хуке -------------------------------------
grep -qxF '    inject_var fakeip_redirect "$fakeip_redirect"' "$src"
grep -qxF '    inject_var fakeip_range "$fakeip_range"' "$src"
grep -Fq 'fakeip_skip="! -d $fakeip_range"' "$src"

eval "$(sed -n '/^    add_prerouting() {/,/^    }$/p' "$src" | sed 's/^    //')"
ipt() { printf '%s\n' "$*" >> "$work/calls"; }
_xkeen_use_divert() { return 1; }
add_multiport_rules() { :; }

name_ipset_deny_mac=xkeen_deny_mac
comment='-m comment --comment xkeen_rule'
comment_tag=xkeen_rule
name_chain=xkeen
table_redirect=nat
table_tproxy=mangle
table=nat
family=iptables
mode_proxy=Redirect
mode_proxy_full=Redirect
networks=tcp
port_dscp_force_proxy_redirect=""
port_dscp_force_proxy_tproxy=""
dscp_force_proxy=""
policy_mark_full=""
user_policies=""
policy_mark=""
port_donor=""
port_exclude=""
proxy_router=off
dscp_proxy=""

fakeip_redirect=on
fakeip_range=198.18.0.0/15
: > "$work/calls"
add_prerouting iptables nat
grep -Fq -- '-A PREROUTING -d 198.18.0.0/15 -m conntrack ! --ctstate INVALID -p tcp -m comment --comment xkeen_rule -j xkeen' "$work/calls"

fakeip_redirect=off
: > "$work/calls"
add_prerouting iptables nat
! grep -Fq -- '198.18.0.0/15' "$work/calls"

echo 'OK: fakeip_redirect config parsing and fake-ip hook rules'
