#!/bin/sh
set -eu
root=${ROOT:-/repo}
src="$root/scripts/_xkeen/02_install/07_install_register/04_register_init.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

extract_top() {
    awk -v fn="$1" '$0 ~ "^" fn "\\(\\) \\{" { f=1 } f { print } f && /^\}$/ { exit }' "$src"
}
extract_nested() {
    awk -v fn="$1" '$0 ~ "^    " fn "\\(\\) \\{" { f=1 } f { print } f && /^    \}$/ { exit }' "$src"
}

# 1. clean_firewall preserves ext_exclude / ext_exclude6 and aborts ip/ipset teardown on clean_run failure
(
    eval "$(extract_top clean_firewall)"
    xkeen_rundir="$work"
    file_netfilter_hook="$work/proxy.sh"
    file_schedule_hook="$work/schedule.sh"
    name_chain=xkeen
    comment_tag=xkeen_rule
    table_mark=0x111
    table_id=111
    name_ipset_deny_mac=xkeen_deny_mac
    keep_killswitch=off
    get_ipver_support() { iptables_supported=true; ip6tables_supported=false; }
    _acquire_nf_lock() { return 0; }
    _release_nf_lock() { return 0; }
    log_router() { :; }

    # Case A: clean_run fails -> ks.hold, ip rule, ipset must stay untouched
    touch "$work/ks.hold"
    : > "$work/ip_calls"
    : > "$work/ipset_calls"
    iptables() {
        case "$*" in
            *" -S") echo '-N xkeen' ;;
            *" -X xkeen") return 1 ;;
            *) return 0 ;;
        esac
    }
    ip6tables() { return 0; }
    ip() {
        echo "$*" >> "$work/ip_calls"
        case "$*" in
            *' rule del '*) return 1 ;;
            *) return 0 ;;
        esac
    }
    ipset() { echo "$*" >> "$work/ipset_calls"; }
    if clean_firewall; then exit 1; fi
    [ -f "$work/ks.hold" ]
    [ ! -s "$work/ip_calls" ]
    [ ! -s "$work/ipset_calls" ]

    # Case B: clean_run succeeds -> user_exclude is flushed/destroyed, ext_exclude and ext_exclude6 are preserved
    iptables() {
        case "$*" in
            *" -S") echo '-P PREROUTING ACCEPT' ;;
            *) return 0 ;;
        esac
    }
    ipset() {
        case "$*" in
            'list -n') printf '%s\n' ext_exclude ext_exclude6 user_exclude ;;
            *) echo "$*" >> "$work/ipset_calls" ;;
        esac
    }
    clean_firewall
    grep -Fq 'flush user_exclude' "$work/ipset_calls"
    grep -Fq 'destroy user_exclude' "$work/ipset_calls"
    ! grep -Fq 'ext_exclude' "$work/ipset_calls"
    ! grep -Fq 'ext_exclude6' "$work/ipset_calls"
)

# 2. _xkeen_unlink_killswitch flushes and deletes orphaned killswitch chain
(
    eval "$(extract_nested _xkeen_unlink_killswitch)"
    name_chain=xkeen
    comment='-m comment --comment xkeen_rule'
    iptables_supported=true
    ip6tables_supported=false
    : > "$work/ks_calls"
    log_router() { echo "$*" >> "$work/ks_log"; }
    iptables() {
        echo "$*" >> "$work/ks_calls"
        case "$*" in
            *'-nL xkeen_killswitch') return 0 ;;
            *'-D PREROUTING '*) return 1 ;;
            *'-nL PREROUTING') echo 'Chain PREROUTING (policy ACCEPT)' ;;
            *) return 0 ;;
        esac
    }
    _xkeen_unlink_killswitch
    grep -Fq -- '-F xkeen_killswitch' "$work/ks_calls"
    grep -Fq -- '-X xkeen_killswitch' "$work/ks_calls"
)

# 3. _xkeen_refill_geo_if_empty destroys temp ipset even when swap fails
(
    eval "$(extract_nested _xkeen_refill_geo_if_empty)"
    printf '1.2.3.0/24\n' > "$work/geo.lst"
    : > "$work/geo_calls"
    log_router() { :; }
    ipset() {
        echo "$*" >> "$work/geo_calls"
        case "$*" in
            'save '*) return 1 ;;
            'swap '*) return 1 ;;
            *) return 0 ;;
        esac
    }
    if _xkeen_refill_geo_if_empty geo_exclude "$work/geo.lst" inet; then exit 1; fi
    grep -Fq 'destroy geo_exclude_renew_tmp' "$work/geo_calls"
)

echo "OK: ext_exclude preserved, fail-safe clean_firewall, unlink_killswitch chain cleanup, geo_tmp destroy"
