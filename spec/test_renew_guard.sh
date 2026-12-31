#!/bin/sh
set -eu
root=${ROOT:-/repo}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
xkeen_rundir=$work
xkeen_config=$work/config
table_id=111
table_mark=0x111
policy_mark=0xffffaaa
eval "$(sed -n '/^_renew_clients() {/,/^proxy_start() {/p' "$root/scripts/_xkeen/02_install/07_install_register/04_register_init.sh" | sed '$d')"
_xkeen_cached_json() { cat "$xkeen_config"; }
ip() {
    case "$*" in
        'link show dev br0') return 0 ;;
        '-4 rule show') cat "$work/rules" ;;
        '-4 rule add pref 1147 from 192.168.1.253 iif br0 fwmark 0x584b004c lookup main suppress_prefixlength 0')
            echo '1147: from 192.168.1.253 fwmark 0x584b004c iif br0 lookup main suppress_prefixlength 0' >> "$work/rules" ;;
        '-4 rule del pref 1147 from 192.168.1.253 iif br0 fwmark 0x584b004c lookup main suppress_prefixlength 0')
            grep -Fv '1147: from 192.168.1.253 fwmark 0x584b004c iif br0 lookup main suppress_prefixlength 0' "$work/rules" > "$work/out" && mv "$work/out" "$work/rules" ;;
        '-4 rule add pref 1148 from 192.168.1.253 iif br0 fwmark 0x584b0044 lookup 4096')
            echo '1148: from 192.168.1.253 fwmark 0x584b0044 iif br0 lookup 4096' >> "$work/rules" ;;
        '-4 rule del pref 1148 from 192.168.1.253 iif br0 fwmark 0x584b0044 lookup 4096')
            grep -Fv '1148: from 192.168.1.253 fwmark 0x584b0044 iif br0 lookup 4096' "$work/rules" > "$work/out" && mv "$work/out" "$work/rules" ;;
        '-4 rule add pref 1148 from 192.168.1.253 iif br0 fwmark 0x584b4401 lookup 102')
            echo '1148: from 192.168.1.253 fwmark 0x584b4401 iif br0 lookup 102' >> "$work/rules" ;;
        '-4 rule del pref 1148 from 192.168.1.253 iif br0 fwmark 0x584b4401 lookup 102')
            grep -Fv '1148: from 192.168.1.253 fwmark 0x584b4401 iif br0 lookup 102' "$work/rules" > "$work/out" && mv "$work/out" "$work/rules" ;;
        '-4 rule add pref 1149 from 192.168.1.253 iif br0 blackhole')
            echo '1149: from 192.168.1.253 iif br0 blackhole' >> "$work/rules" ;;
        '-4 rule del pref 1149 from 192.168.1.253 iif br0 blackhole')
            grep -Fv '1149: from 192.168.1.253 iif br0 blackhole' "$work/rules" > "$work/out" && mv "$work/out" "$work/rules" ;;
        *) echo "unexpected: $*" >&2; return 1 ;;
    esac
}
printf '%s\n' \
    '0: from all lookup local' \
    '1146: from all fwmark 0x111 lookup 111' \
    '1150: from all fwmark 0xffffaaa lookup 4096' \
    '1152: from all fwmark 0xffffccc lookup 102' \
    '32766: from all lookup main' > "$work/rules"
user_policies='extra|ffffccc|include|443'
echo '{}' > "$xkeen_config"
_renew_sync start
[ ! -e "$work/renew.clients" ]
[ ! -e "$work/renew.direct" ]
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
[ "$(grep -c '0x584b004c' "$work/rules")" = 1 ]
[ "$(grep -c '0x584b0044' "$work/rules")" = 1 ]
[ "$(grep -c '0x584b4401' "$work/rules")" = 1 ]
[ "$(grep -c blackhole "$work/rules")" = 1 ]
grep -Fxq '1148: from 192.168.1.253 fwmark 0x584b4401 iif br0 lookup 102' "$work/rules"
echo '200: from all lookup 200' >> "$work/rules"
if _renew_sync start; then exit 1; fi
[ "$(grep -c blackhole "$work/rules")" = 1 ]
_renew_sync stop
[ ! -f "$work/renew.clients" ]
[ ! -f "$work/renew.direct" ]
! grep -q '0x584b004c' "$work/rules" || exit 1
! grep -q '0x584b0044' "$work/rules" || exit 1
! grep -q '0x584b4401' "$work/rules" || exit 1
! grep -q blackhole "$work/rules" || exit 1
grep -q '200: from all lookup 200' "$work/rules"

# Verify _renew_classify preserves Direct, IPSet, GeoIP override, DSCP 61/62, policy include ports, LAN, and CONNMARK guard
eval "$(sed -n '/^    _renew_classify() {/,/^    }$/p' "$root/scripts/_xkeen/02_install/07_install_register/04_register_init.sh")"
ip() {
    case "$*" in
        '-4 route show table all default')
            printf '%s\n' 'default via 192.0.2.1 dev wan0' 'default via 10.98.0.2 dev wan1 metric 200' ;;
        '-4 route show table main')
            printf '%s\n' 'default via 192.0.2.1 dev wan0' '0.0.0.0/0 dev wg0' \
                '192.168.1.0/24 dev br0 proto kernel scope link src 192.168.1.1' \
                '192.0.2.0/24 dev wan0 proto kernel scope link src 192.0.2.2' \
                '10.98.0.0/24 dev wan1 proto kernel scope link src 10.98.0.10' \
                '10.10.0.0/24 via 192.168.1.2 dev br0' '172.16.5.0/24 dev wg0' \
                '203.0.113.0/24 via 192.0.2.1 dev wan0' ;;
        *) return 1 ;;
    esac
}
renew_clients='192.168.1.253 br0'
renew_policy_direct='ffffccc 102 0x584b4401'
name_chain='xkeen'
comment_tag='xkeen_rule'
dscp_force_proxy='61'
dscp_proxy=''
policy_mark='0xffffaaa'
policy_mark_full='0xffffbbb'
user_policies='extra|ffffccc|include|443'
mode_proxy='Hybrid'
port_donor='80,443'
_xkeen_v4_nat_rules='-A xkeen -d 192.168.0.0/16 -m comment --comment xkeen_rule -j RETURN
-A xkeen -m set --match-set user_exclude dst -m comment --comment xkeen_rule -j RETURN
-A xkeen -m set --match-set geo_exclude dst -m set ! --match-set geo_override dst -m comment --comment xkeen_rule -j RETURN
-A xkeen -m dscp --dscp 62 -m comment --comment xkeen_rule -j RETURN
-A xkeen -m dscp --dscp 61 -m comment --comment xkeen_rule -j RETURN'
_xkeen_v4_mangle_rules='-A xkeen -m set --match-set user_exclude dst -m comment --comment xkeen_rule -j RETURN
-A xkeen -p udp -m mark ! --mark 0x0 -m comment --comment xkeen_rule -j CONNMARK --save-mark'
_renew_classify
printf '%s\n' "$_xkeen_v4_mangle_rules" | grep -Fq -- '-d 192.168.1.0/24 -m comment --comment xkeen_rule -j MARK --set-mark 0x584b004c'
# Static routes via LAN and tunnel devices are local, routes via WAN and 0.0.0.0/0 are not
printf '%s\n' "$_xkeen_v4_mangle_rules" | grep -Fq -- '-d 10.10.0.0/24 -m comment --comment xkeen_rule -j MARK --set-mark 0x584b004c'
printf '%s\n' "$_xkeen_v4_mangle_rules" | grep -Fq -- '-d 172.16.5.0/24 -m comment --comment xkeen_rule -j MARK --set-mark 0x584b004c'
! printf '%s\n' "$_xkeen_v4_mangle_rules" | grep -Fq -- '203.0.113.0/24' || exit 1
! printf '%s\n' "$_xkeen_v4_mangle_rules" | grep -Fq -- '0.0.0.0/0' || exit 1
! printf '%s\n' "$_xkeen_v4_mangle_rules" | grep -Fq -- '192.0.2.0/24' || exit 1
! printf '%s\n' "$_xkeen_v4_mangle_rules" | grep -Fq -- '10.98.0.0/24' || exit 1
printf '%s\n' "$_xkeen_v4_mangle_rules" | grep -Fq -- '-m mark --mark 0xffffaaa -m set --match-set user_exclude dst -m dscp ! --dscp 61 -m connmark ! --mark 0xffffbbb -m comment --comment xkeen_rule -j MARK --set-mark 0x584b0044'
printf '%s\n' "$_xkeen_v4_mangle_rules" | grep -Fq -- '-m mark --mark 0xffffaaa -m set --match-set geo_exclude dst -m set ! --match-set geo_override dst -m dscp ! --dscp 61 -m connmark ! --mark 0xffffbbb -m comment --comment xkeen_rule -j MARK --set-mark 0x584b0044'
printf '%s\n' "$_xkeen_v4_mangle_rules" | grep -Fq -- '-m mark --mark 0xffffaaa -m dscp --dscp 62 -m connmark ! --mark 0xffffbbb -m comment --comment xkeen_rule -j MARK --set-mark 0x584b0044'
printf '%s\n' "$_xkeen_v4_mangle_rules" | grep -Fq -- '-p tcp -m mark --mark 0xffffccc -m multiport ! --dports 443 -m dscp ! --dscp 61 -m connmark ! --mark 0xffffbbb -m comment --comment xkeen_rule -j MARK --set-mark 0x584b4401'
printf '%s\n' "$_xkeen_v4_mangle_rules" | grep -Fq -- '-p tcp -m mark --mark 0x0 -m connmark --mark 0xffffccc -m multiport ! --dports 443 -m dscp ! --dscp 61 -m connmark ! --mark 0xffffbbb -m comment --comment xkeen_rule -j MARK --set-mark 0x584b4401'
! printf '%s\n' "$_xkeen_v4_mangle_rules" | grep -Fq -- '-m dscp --dscp 61 ' || exit 1
printf '%s\n' "$_xkeen_v4_mangle_rules" | grep -Fq -- '-m mark ! --mark 0x584b0044/0xfffffff7 -m mark ! --mark 0x584b4400/0xffffff00 -j CONNMARK'
echo "OK: opt-in, validation, repeated start, conflict, scoped stop, direct/ipset/dscp/policy-include/connmark/multi-wan/lan classify"
