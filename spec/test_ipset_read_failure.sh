#!/bin/sh
# shellcheck disable=SC2329
set -eu
root=${ROOT:-/repo}
src="$root/scripts/_xkeen/02_install/07_install_register/04_register_init.sh"
eval "$(awk '/^load_user_ipset_family\(\) \{/,/^}/' "$src")"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
ipset() {
    case "$1" in
        list) return 1 ;;
        create) echo "$2" >"$work/main" ;;
        restore) cat >"$work/batch" ;;
    esac
}
echo '192.0.2.0/24' >"$work/list"
sed() { echo 198.51.100.0/24; return 1; }
if load_user_ipset_family geo_test inet '[0-9./]+' "$work/list"; then exit 1; fi
if [ -f "$work/batch" ] && grep -q '^swap ' "$work/batch"; then exit 1; fi
unset -f sed
load_user_ipset_family geo_test inet '[0-9./]+' "$work/list"
grep -qx geo_test "$work/main"
grep -qx 'add geo_test_tmp 192.0.2.0/24' "$work/batch"
grep -qx 'swap geo_test geo_test_tmp' "$work/batch"
: >"$work/list"
load_user_ipset_family geo_test inet '[0-9./]+' "$work/list"
grep -qx 'swap geo_test geo_test_tmp' "$work/batch"
echo 'OK   failed input cannot swap, valid empty input can'
