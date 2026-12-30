#!/bin/sh
# shellcheck disable=SC2034,SC2329
set -eu
root=${ROOT:-/repo}
src="$root/scripts/_xkeen/02_install/07_install_register/04_register_init.sh"
expr=$(awk '/policy_table=\$\(ip .*awk -v policy=/ {p=1} p {print} p && /}[[:punct:]]\)$/ {exit}' "$src")
policy_mark=0x1a
ip() {
    [ "$1" = "-$ip_version" ] || return 1
    printf '%s\n' '10: from all fwmark 0x1ab lookup 111' '20: from all fwmark 0x01A/0xffffffff lookup 222 proto static'
}
for ip_version in 4 6; do
    eval "$expr"
    [ "$policy_table" = 222 ]
done
echo 'OK   exact policy mark and lookup for IPv4 and IPv6'
