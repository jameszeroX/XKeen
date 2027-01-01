#!/bin/sh
set -u

SCRIPT="scripts/_xkeen/02_install/07_install_register/04_register_init.sh"
PASS=0
FAIL=0
check() {
    if [ "$2" = "$3" ]; then
        echo "PASS: $1"
        PASS=$((PASS + 1))
    else
        echo "FAIL: $1 (got=$2 want=$3)"
        FAIL=$((FAIL + 1))
    fi
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

xkeen_rundir="$tmp/run"
mkdir -p "$xkeen_rundir"
file_netfilter_hook="$tmp/proxy.sh"
HOOK_MARK="xkeen-hook-marker"
name_client="xray"
mode_proxy="TProxy"
start_attempts=1
red=""; yellow=""; reset=""
HOOK_CALLS=0
HOOK_RC=0
HOOK_EMPTY=0
WARN_LOG="$tmp/warn.log"

reset_case() {
    : > "$WARN_LOG"
    HOOK_CALLS=0; HOOK_RC="$1"; HOOK_EMPTY=0
    printf '%s\n' "$HOOK_MARK" > "$file_netfilter_hook"
}

_acquire_proxy_mutex() { mkdir -p "$xkeen_rundir/proxy.mutex.d"; return 0; }
_release_proxy_mutex() { rm -rf "$xkeen_rundir/proxy.mutex.d"; }
proxy_status() { return 0; }
# Как настоящий clean_firewall: обнуляет netfilter-хук.
clean_firewall() { : > "$file_netfilter_hook"; return 0; }
cleanup_fd_monitor() { :; }
killall() { return 0; }
pidof() { return 0; }
usleep() { :; }
log_router() { :; }
# Настоящий log_error_terminal завершает процесс; proxy_stop должен вернуть 1,
# успев восстановить перехват.
log_error_terminal() { exit 99; }
log_warning_terminal() { printf '%s\n' "$1" >> "$WARN_LOG"; }
_apply_startup_hook() {
    HOOK_CALLS=$((HOOK_CALLS + 1))
    [ -s "$file_netfilter_hook" ] || HOOK_EMPTY=1
    return "$HOOK_RC"
}

eval "$(sed -n '/^proxy_stop() {$/,/^}$/p' "$SCRIPT")"

# Case 1: stop fails, hook restores rules
reset_case 0
proxy_stop >/dev/null 2>&1; rc=$?
check "exhausted stop returns 1" "$rc" "1"
check "mutex released after exhausted stop" "$( [ -d "$xkeen_rundir/proxy.mutex.d" ] && echo held || echo free )" "free"
check "interception restore hook called" "$HOOK_CALLS" "1"
check "hook file restored before apply" "$HOOK_EMPTY" "0"
grep -q "^$HOOK_MARK$" "$file_netfilter_hook"; check "hook content restored" "$?" "0"
grep -q 'восстановлены' "$WARN_LOG"; check "logs rules restored" "$?" "0"

# Case 2: stop fails, hook also fails -> explicit warning, still rc=1
reset_case 1
proxy_stop >/dev/null 2>&1; rc=$?
check "exhausted stop with failed restore returns 1" "$rc" "1"
check "mutex released when restore fails" "$( [ -d "$xkeen_rundir/proxy.mutex.d" ] && echo held || echo free )" "free"
grep -q 'правила перехвата сняты' "$WARN_LOG"; check "logs rules removed" "$?" "0"

# Case 3: no saved hook -> hook not applied, explicit warning, still rc=1
reset_case 0
: > "$file_netfilter_hook"
proxy_stop >/dev/null 2>&1; rc=$?
check "exhausted stop without hook returns 1" "$rc" "1"
check "hook not applied without saved hook" "$HOOK_CALLS" "0"
grep -q 'правила перехвата сняты' "$WARN_LOG"; check "logs rules removed without hook" "$?" "0"

echo "Total: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
