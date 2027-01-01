#!/bin/sh
# Потоки сортируются по числу пакетов.
set -eu
root=${ROOT:-/repo}
sortline=$(grep -F "/proc/net/nf_conntrack | sort" "$root/scripts/xkeen" | sed "s/.*nf_conntrack | //")
[ -n "$sortline" ]
got=$(printf '5\tc\n900\ta\n40\tb\n' | eval "$sortline" | tr '\n' ' ')
[ "$got" = 'a b c ' ]
echo 'OK   exclude-watch order'
