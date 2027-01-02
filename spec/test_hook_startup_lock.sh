#!/bin/sh
# Regression: startup hook (_XKEEN_STARTUP=1) waits longer for netfilter.lock.d
# while regular NDM events keep the 5s (50-try) cap.
set -u

root=${ROOT:-${XKEEN_REPO:-/repo}}
[ -d "$root/scripts" ] || root="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$root/scripts/_xkeen/02_install/07_install_register/04_register_init.sh"

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT INT TERM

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

LOCK_BLOCK=$(awk '/^    _xkeen_nf_lock="\$_xkeen_rundir\/netfilter\.lock\.d"$/{f=1} f{print} f && /\[ -n "\$_xkeen_lock_owned" \] \|\| exit 1/{exit}' "$SRC")
eval "$(awk '/^_lock_reap\(\) \{/,/^\}$/;/^_lock_drop\(\) \{/,/^\}$/' "$SRC")"

run_lock_case() {
    _mode="$1"
    _release_at="$2"
    _d="$tmp/case_${_mode}_${_release_at}"
    mkdir -p "$_d/netfilter.lock.d"
    printf '%s\n' "$$" > "$_d/netfilter.lock.d/pid"
    (
        _xkeen_rundir="$_d"
        _ticks=0
        usleep() {
            _ticks=$((_ticks + 1))
            if [ "$_release_at" -gt 0 ] && [ "$_ticks" -eq "$_release_at" ]; then
                rm -rf "$_d/netfilter.lock.d"
            fi
        }
        sleep() { usleep 100000; }
        [ "$_mode" = "startup" ] && _XKEEN_STARTUP=1 || _XKEEN_STARTUP=0
        eval "$LOCK_BLOCK"
        exit 0
    )
}

# 1. Normal NDM event: lock released at tick 70 (>50) -> fails with rc=1
if run_lock_case ndm 70; then rc=0; else rc=$?; fi
check "NDM event times out at 50 tries when lock held 70 ticks" "$rc" 1

# 2. Startup hook (_XKEEN_STARTUP=1): lock released at tick 70 (<300) -> succeeds with rc=0
if run_lock_case startup 70; then rc=0; else rc=$?; fi
check "startup hook waits past 50 tries and acquires lock at tick 70" "$rc" 0

# 3. Startup hook (_XKEEN_STARTUP=1): lock never released -> still fails closed with rc=1
if run_lock_case startup 0; then rc=0; else rc=$?; fi
check "startup hook still fails closed after 300 tries" "$rc" 1

# 4. Verify _apply_startup_hook sets _XKEEN_STARTUP=1
if grep -Fq '_XKEEN_STARTUP=1 _XKEEN_DENY_MAC_SYNCED="$synced" sh "$file_netfilter_hook"' "$SRC"; then rc=0; else rc=$?; fi
check "_apply_startup_hook passes _XKEEN_STARTUP=1" "$rc" 0

printf '\n=== passed: %s, failed: %s ===\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
