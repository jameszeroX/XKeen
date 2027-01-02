#!/bin/sh
# Regression tests for netfilter hook false-failure paths (PR #357 audit).
set -u

root=${ROOT:-.}
SRC="$root/scripts/_xkeen/02_install/07_install_register/04_register_init.sh"
PASS=0
FAIL=0

check() {
    if [ "$2" = "$3" ]; then
        printf 'OK   %s\n' "$1"
        PASS=$((PASS + 1))
    else
        printf 'FAIL %s: expected [%s], got [%s]\n' "$1" "$3" "$2"
        FAIL=$((FAIL + 1))
    fi
}

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT INT TERM
WARN_LOG="$tmp/warn.log"
log_router() { printf '%s: %s\n' "$1" "$2" >> "$WARN_LOG"; }
printf '192.0.2.0/24\n' > "$tmp/geo4.lst"
printf '2001:db8::/32\n' > "$tmp/geo6.lst"

eval "$(sed -n '/^    _xkeen_refill_geo_if_empty() {/,/^    }/p' "$SRC")"
eval "$(sed -n '/^    configure_route() {/,/^    }/p' "$SRC")"
eval "$(sed -n '/^_apply_startup_hook() {/,/^}/p' "$SRC")"

# 1. swap succeeds, trailing destroy fails -> rc=0 + warn logged
: > "$WARN_LOG"
SWAPPED=0
ipset() {
    case "$1" in
        list) return 0 ;;
        save)
            [ "$2" = "geo_exclude" ] && return 1
            printf 'add geo_exclude_renew_tmp 192.0.2.0/24\n'
            return 0
            ;;
        create|flush|restore) return 0 ;;
        swap) SWAPPED=1; return 0 ;;
        destroy) return 1 ;;
    esac
}
if _xkeen_refill_geo_if_empty geo_exclude "$tmp/geo4.lst" inet; then rc=0; else rc=$?; fi
check "refill returns 0 when swap succeeded and destroy failed" "$rc" 0
check "refill performed swap" "$SWAPPED" 1
grep -q 'Не удалось удалить временный набор' "$WARN_LOG"; check "refill logs destroy warning" "$?" 0

# 2. Empty existing flagged geo_exclude / geo_exclude6 -> list -n skips create -exist
for spec in "geo_exclude:$tmp/geo4.lst:inet" "geo_exclude6:$tmp/geo6.lst:inet6"; do
    s=$(printf '%s' "$spec" | cut -d: -f1)
    f=$(printf '%s' "$spec" | cut -d: -f2-)
    fam="${f##*:}"
    f="${f%:*}"
    SWAPPED=0
    CREATED_MAIN=0
    ipset() {
        case "$1" in
            list) [ "$3" = "$s" ] && return 0; return 1 ;;
            save)
                [ "$2" = "$s" ] && return 1
                printf 'add %s_renew_tmp 192.0.2.0/24\n' "$s"
                return 0
                ;;
            create)
                [ "$2" = "$s" ] && { CREATED_MAIN=1; return 1; }
                return 0
                ;;
            flush|restore) return 0 ;;
            swap) SWAPPED=1; return 0 ;;
            destroy) return 0 ;;
        esac
    }
    if _xkeen_refill_geo_if_empty "$s" "$f" "$fam"; then rc=0; else rc=$?; fi
    check "flagged empty $s refills cleanly" "$rc" 0
    check "flagged empty $s not recreated" "$CREATED_MAIN" 0
    check "flagged empty $s swapped" "$SWAPPED" 1
done

# 3. configure_route filters prohibit/throw/local/broadcast/anycast/multicast (IPv4)
mode_proxy="TProxy"; mode_proxy_full="off"; allow_noisp="off"
table_id=111; table_mark=0x111; policy_mark=""; _xkeen_rundir="$tmp/run"; mkdir -p "$_xkeen_rundir"
ip() {
    case "$*" in
        "-4 route show default") echo "default via 192.0.2.1 dev eth0"; return 0 ;;
        "-o -4 route show table 111") return 2 ;;
        "-4 route show table 111") cat "$tmp/t111" 2>/dev/null || return 2 ;;
        "-o -4 route show table main")
            printf 'default via 192.0.2.1 dev eth0\nprohibit 198.51.100.0/24\nthrow 203.0.113.0/24\nlocal 127.0.0.0/8 dev lo\nbroadcast 192.0.2.255 dev eth0\nanycast 192.0.2.1 dev eth0\nmulticast 224.0.0.0/4 dev eth0\n192.0.2.0/24 dev eth0 proto kernel\n'
            return 0
            ;;
        "-4 route flush table 111") return 2 ;;
        "-4 route add local default dev lo table 111") echo "local default dev lo" > "$tmp/t111"; return 0 ;;
        "-4 route add table 111 192.0.2.0/24"*) echo "192.0.2.0/24 dev eth0" >> "$tmp/t111"; return 0 ;;
        "-4 route add table 111 "*) echo "UNEXPECTED_ROUTE: $*" >> "$WARN_LOG"; return 2 ;;
        "-4 rule del "*) return 0 ;;
        "-4 rule add fwmark 0x111 lookup 111") echo "0: from all fwmark 0x111 lookup 111" > "$tmp/r111"; return 0 ;;
        "-4 rule show") cat "$tmp/r111" 2>/dev/null; return 0 ;;
    esac
    return 0
}
if configure_route 4; then rc=0; else rc=$?; fi
check "configure_route 4 skips control routes and keeps unicast" "$rc" 0
grep -q '192.0.2.0/24' "$tmp/t111"; check "configure_route 4 copied unicast route" "$?" 0

# 4. configure_route IPv6 skips prohibit/fe80: and fails loudly on real unicast error
: > "$WARN_LOG"
rm -f "$tmp/t111_6" "$tmp/r111_6"
ip() {
    case "$*" in
        "-6 route show default") echo "default via fe80::1 dev eth0"; return 0 ;;
        "-o -6 route show table 111") return 2 ;;
        "-6 route show table 111") cat "$tmp/t111_6" 2>/dev/null || return 2 ;;
        "-o -6 route show table main")
            printf 'default via fe80::1 dev eth0\nfe80::/64 dev eth0\nprohibit 2001:db8:dead::/48\n2001:db8:1::/64 dev eth0\n'
            return 0
            ;;
        "-6 route flush table 111") return 2 ;;
        "-6 route add local default dev lo table 111") echo "local default dev lo" > "$tmp/t111_6"; return 0 ;;
        "-6 route add table 111 2001:db8:1::/64"*) return 2 ;; # real error!
        "-6 rule del "*) return 0 ;;
        "-6 rule add fwmark 0x111 lookup 111") echo "0: from all fwmark 0x111 lookup 111" > "$tmp/r111_6"; return 0 ;;
        "-6 rule show") cat "$tmp/r111_6" 2>/dev/null; return 0 ;;
    esac
    return 0
}
if configure_route 6; then rc=0; else rc=$?; fi
check "configure_route 6 fails on real unicast route error" "$rc" 1
grep -q '2001:db8:1::/64' "$WARN_LOG"; check "configure_route 6 logs failing route line" "$?" 0
check "configure_route 6 still adds fwmark rule" "$( [ -f "$tmp/r111_6" ] && echo yes || echo no )" "yes"

# 4b. configure_route IPv6 with main default present, but policy table 4096 has no default (diogen repro)
: > "$WARN_LOG"
rm -f "$tmp/t111_6p" "$tmp/r111_6p"
policy_mark="0xffffaaa"
SLEEP_CALLS=0
sleep() { SLEEP_CALLS=$((SLEEP_CALLS + 1)); }
ip() {
    case "$*" in
        "-6 rule show")
            printf '0: from all lookup local\n1150: from all fwmark 0xffffaaa lookup 4096\n'
            [ -f "$tmp/r111_6p" ] && cat "$tmp/r111_6p"
            return 0
            ;;
        "-6 route show default") echo "default dev nwg1 metric 1024"; return 0 ;;
        "-o -6 route show table 111") return 2 ;;
        "-6 route show table 111") cat "$tmp/t111_6p" 2>/dev/null || return 2 ;;
        "-o -6 route show table 4096")
            printf '2001:2::c633:6425 dev ezcfg0 metric 256 linkdown pref medium\nfe80::/64 dev br0 metric 256 pref medium\n'
            return 0
            ;;
        "-6 route flush table 111") return 2 ;;
        "-6 route add local default dev lo table 111") echo "local default dev lo" > "$tmp/t111_6p"; return 0 ;;
        "-6 route add table 111 2001:2::c633:6425"*) echo "2001:2::c633:6425 dev ezcfg0 metric 256 pref medium" >> "$tmp/t111_6p"; return 0 ;;
        "-6 rule del "*) return 0 ;;
        "-6 rule add fwmark 0x111 lookup 111") echo "9: from all fwmark 0x111 lookup 111" > "$tmp/r111_6p"; return 0 ;;
    esac
    return 0
}
if configure_route 6; then rc=0; else rc=$?; fi
unset -f sleep
policy_mark=""
check "configure_route 6 succeeds when policy table 4096 lacks IPv6 default" "$rc" 0
check "configure_route 6 does not sleep 4s waiting for IPv6 policy default" "$SLEEP_CALLS" 0
check "configure_route 6 installs IPv6 fwmark rule" "$( [ -f "$tmp/r111_6p" ] && echo yes || echo no )" "yes"

# 5. _apply_startup_hook: _deny_pid failure passes SYNCED=0; real hook failure restores ks.hold
xkeen_rundir="$tmp/ks"; mkdir -p "$xkeen_rundir"
file_netfilter_hook="$tmp/hook.sh"
printf 'echo "$_XKEEN_DENY_MAC_SYNCED" > "%s/synced"; exit 0\n' "$tmp" > "$file_netfilter_hook"
printf 'hold\n' > "$xkeen_rundir/ks.hold"
( exit 1 ) &
_deny_pid=$!
if _apply_startup_hook; then rc=0; else rc=$?; fi
check "_apply_startup_hook succeeds when _deny_pid fails and hook succeeds" "$rc" 0
check "_apply_startup_hook passes _XKEEN_DENY_MAC_SYNCED=0" "$(cat "$tmp/synced")" 0
check "ks.hold removed after successful hook" "$( [ -f "$xkeen_rundir/ks.hold" ] && echo yes || echo no )" "no"

printf 'exit 1\n' > "$file_netfilter_hook"
printf 'hold\n' > "$xkeen_rundir/ks.hold"
if _apply_startup_hook; then rc=0; else rc=$?; fi
check "_apply_startup_hook fails when critical hook fails" "$rc" 1
check "ks.hold restored when critical hook fails" "$( [ -f "$xkeen_rundir/ks.hold" ] && echo yes || echo no )" "yes"

# 6. Verify all 4 success-path deny-mac calls do NOT set _nf_rc=1
bad_sync=$(grep -c '_xkeen_sync_deny_mac_ipset || _nf_rc=1' "$SRC" || true)
check "no _xkeen_sync_deny_mac_ipset || _nf_rc=1 remains" "$bad_sync" 0

# 7. configure_route 4 deduplicates same (prefix, metric) and keeps different metrics
: > "$WARN_LOG"
rm -f "$tmp/t111_dup" "$tmp/r111_dup"
policy_mark=""; policy_table=""
ip() {
    case "$*" in
        "-4 route show default") echo "default via 192.0.2.1 dev eth0"; return 0 ;;
        "-o -4 route show table 111") return 2 ;;
        "-4 route show table 111") cat "$tmp/t111_dup" 2>/dev/null || return 2 ;;
        "-o -4 route show table main")
            printf 'default via 192.0.2.1 dev eth0\n192.168.3.0/24 dev br2 metric 1000\n192.168.3.0/24 via 192.168.0.187 dev br0 metric 1000\n192.168.4.0/24 dev br3\n192.168.4.0/24 via 192.168.0.188 dev br0 metric 1000\n'
            return 0
            ;;
        "-4 route flush table 111") return 2 ;;
        "-4 route add local default dev lo table 111") echo "local default dev lo" > "$tmp/t111_dup"; return 0 ;;
        "-4 route add table 111 "*)
            shift 5
            printf '%s\n' "$*" >> "$tmp/t111_dup"
            return 0
            ;;
        "-4 rule del "*) return 0 ;;
        "-4 rule add fwmark 0x111 lookup 111") echo "0: from all fwmark 0x111 lookup 111" > "$tmp/r111_dup"; return 0 ;;
        "-4 rule show") cat "$tmp/r111_dup" 2>/dev/null; return 0 ;;
    esac
    return 0
}
if configure_route 4; then rc=0; else rc=$?; fi
check "configure_route 4 dedup succeeds" "$rc" 0
check "configure_route 4 dedups equal (prefix, metric)" "$(grep -c '^192.168.3.0/24 ' "$tmp/t111_dup")" 1
check "configure_route 4 keeps first equal-metric route" "$(grep -c '^192.168.3.0/24 dev br2 metric 1000$' "$tmp/t111_dup")" 1
check "configure_route 4 keeps distinct metrics for same prefix" "$(grep -c '^192.168.4.0/24 ' "$tmp/t111_dup")" 2

printf '\n=== passed: %s, failed: %s ===\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
