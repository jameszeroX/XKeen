#!/bin/sh
# shellcheck disable=SC2034,SC2329  # Globals and stubs are read by extracted production functions.
set -u

root=${ROOT:-/repo}
work=$(mktemp -d) || exit 1
trap 'rm -rf "$work"' EXIT INT TERM
pass=0
fail=0
check() {
    if [ "$2" = "$3" ]; then
        printf 'OK   %s\n' "$1"
        pass=$((pass + 1))
    else
        printf 'FAIL %s: expected [%s], got [%s]\n' "$1" "$3" "$2"
        fail=$((fail + 1))
    fi
}
extract() {
    awk -v name="$1" '$0 == name "() {" { on=1 } on { print } on && /^}/ { exit }' "$2"
}
file="$root/scripts/_xkeen/02_install/07_install_register/04_register_init.sh"
eval "$(extract clean_firewall "$file")"
eval "$(extract _xkeen_tagged_snapshot "$file")"

xkeen_rundir="$work/run"
mkdir -p "$xkeen_rundir"
iptables_supported=true
ip6tables_supported=false
keep_killswitch=off
name_chain=xkeen_test
name_ipset_deny_mac=xkeen_test_deny
file_netfilter_hook="$work/no-netfilter-hook"
file_schedule_hook="$work/no-schedule-hook"
comment_tag='--comment xkeen-test'
table_mark=1
table_id=100
lock_release_count=0
_xkeen_lock_owned=1

_acquire_nf_lock() { return 0; }
_release_nf_lock() { lock_release_count=$((lock_release_count + 1)); return 0; }
get_ipver_support() { iptables_supported=true; ip6tables_supported=false; }
command() { return 1; }
iptables() {
    case " $* " in
        *" -S _NDM_HOTSPOT_DNSREDIR "*) return 1 ;;
        *" -S "*)
            printf '%s\n' '-N xkeen_test' '-A PREROUTING -m comment --comment xkeen-test -j xkeen_test'
            return 0
            ;;
        *" -D "*|*" -F "*|*" -X "*) return 1 ;;
    esac
    return 0
}

clean_firewall
rc=$?
check 'cleanup failure is returned to caller' "$rc" 1
check 'network lock is still released after cleanup failure' "$lock_release_count" 1

# A late read failure must not invalidate even the first family's hook/rules.
log_router() { printf '%s\n' "$*" >> "$work/log"; }
get_ipver_support() { iptables_supported=true; ip6tables_supported=true; }
iptables() {
    case "$*" in
        *" -S") echo '-N xkeen_test' ;;
        *" -S "*) return 1 ;;
        *) echo "$*" >> "$work/writes" ;;
    esac
}
ip6tables() {
    [ "$*" != "-w -t mangle -nL --line-numbers" ] || return 1
    if [ "$*" = "-w -t mangle -S" ]; then
        [ "$partial" = no ] || echo '-N xkeen_test'
        echo "Can't find library for match 'ndmmark'" >&2
        return 1
    fi
    iptables "$@"
}
for partial in yes no; do
    echo 'mode_proxy=Hybrid' > "$file_netfilter_hook"
    : > "$work/writes"
    : > "$work/log"
    lock_release_count=0
    clean_firewall 2>"$work/err"
    check "reject failed dump (partial=$partial)" "$?" 1
    check 'preserve hook' "$(cat "$file_netfilter_hook")" 'mode_proxy=Hybrid'
    check 'no firewall writes' "$(cat "$work/writes")" ''
    check 'release lock' "$lock_release_count" 1
    grep -q 'ip6tables.*mangle' "$work/log"
    check 'identify failed table' "$?" 0
done

# A complete read of an inactive family can still contain stale rules.
get_ipver_support() { iptables_supported=true; ip6tables_supported=false; }
ip6tables() { iptables "$@"; }
: > "$work/writes"
clean_firewall
check 'complete snapshots allow cleanup' "$?" 0
check 'all four snapshots are processed' "$(grep -c ' -X xkeen_test' "$work/writes")" 4
check 'successful cleanup clears hook' "$(cat "$file_netfilter_hook")" ''

comment_tag=xkeen_rule
iptables() {
    case "$*" in
        "-w -t nat -S")
            echo '-P PREROUTING ACCEPT'
            echo "Can't find library for match 'ndmmark'" >&2
            return 1 ;;
        "-w -t nat -nL --line-numbers")
            printf '%s\n' 'Chain PREROUTING (policy ACCEPT)' '1 NDM all -- ndmmark' \
                '2 xkeen_test tcp -- /* xkeen_rule */' 'Chain OUTPUT (policy ACCEPT)' \
                'Chain xkeen_test (1 references)' ;;
        "-w -t nat -S PREROUTING 2")
            echo "-A PREROUTING -m comment --comment $actual_tag -j xkeen_test" ;;
        *" -S") echo '-P OUTPUT ACCEPT' ;;
        *) echo "$*" >> "$work/writes" ;;
    esac
}
ip6tables() { return 1; }
actual_tag=foreign
echo 'mode_proxy=Hybrid' > "$file_netfilter_hook"
: > "$work/writes"
clean_firewall
check 'reject changed rule number' "$?" 1
check 'leave foreign rule intact' "$(cat "$work/writes")" ''
check 'retain hook on inconsistent reads' "$(cat "$file_netfilter_hook")" 'mode_proxy=Hybrid'
actual_tag=xkeen_rule
clean_firewall
check 'recover from ndmmark' "$?" 0
check 'delete only by full rule and flush owned chain' "$(cat "$work/writes")" '-w -t nat -D PREROUTING -m comment --comment xkeen_rule -j xkeen_test
-w -t nat -F xkeen_test
-w -t nat -X xkeen_test'

get_ipver_support() { iptables_supported=true; ip6tables_supported=true; }
ip6tables() { echo 'Table does not exist' >&2; return 1; }
actual_tag='"xkeen_rule"'
: > "$work/writes"
clean_firewall
check 'absent table is optional' "$?" 0
check 'quoted tag deleted by argv' "$(grep -c -- '--comment xkeen_rule -j' "$work/writes")" 1
ip6tables() { echo 'read failure' >&2; return 1; }
: > "$work/writes"
clean_firewall best_effort
check 'partial cleanup reports failure' "$?" 1
check 'readable table cleaned' "$(grep -c -- '-X xkeen_test' "$work/writes")" 1

printf '\n=== passed: %s, failed: %s ===\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
