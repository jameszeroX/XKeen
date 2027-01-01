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
name_client="xray"
mode_proxy="TProxy"
start_attempts=1
red=""; yellow=""; reset=""
HOOK_CALLS=0
HOOK_RC=0
WARN_LOG="$tmp/warn.log"

_acquire_proxy_mutex() { mkdir -p "$xkeen_rundir/proxy.mutex.d"; return 0; }
_release_proxy_mutex() { rm -rf "$xkeen_rundir/proxy.mutex.d"; }
proxy_status() { return 0; }
clean_firewall() { return 0; }
cleanup_fd_monitor() { :; }
killall() { return 0; }
pidof() { return 0; }
usleep() { :; }
log_router() { :; }
log_error_terminal() { :; }
log_warning_terminal() { printf '%s\n' "$1" >> "$WARN_LOG"; }
_apply_startup_hook() { HOOK_CALLS=$((HOOK_CALLS + 1)); return "$HOOK_RC"; }

eval "$(sed -n '/^proxy_stop() {$/,/^}$/p' "$SCRIPT")"

# Case 1: stop fails, hook restores rules
: > "$WARN_LOG"
HOOK_CALLS=0; HOOK_RC=0
proxy_stop >/dev/null 2>&1; rc=$?
check "exhausted stop returns 1" "$rc" "1"
check "mutex released after exhausted stop" "$( [ -d "$xkeen_rundir/proxy.mutex.d" ] && echo held || echo free )" "free"
check "interception restore hook called" "$HOOK_CALLS" "1"
grep -q 'восстановлены' "$WARN_LOG"; check "logs rules restored" "$?" "0"

# Case 2: stop fails, hook also fails -> explicit warning, still rc=1
: > "$WARN_LOG"
HOOK_CALLS=0; HOOK_RC=1
proxy_stop >/dev/null 2>&1; rc=$?
check "exhausted stop with failed restore returns 1" "$rc" "1"
check "mutex released when restore fails" "$( [ -d "$xkeen_rundir/proxy.mutex.d" ] && echo held || echo free )" "free"
grep -q 'правила перехвата сняты' "$WARN_LOG"; check "logs rules removed" "$?" "0"

echo "Total: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
