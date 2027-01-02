#!/bin/sh
# shellcheck disable=SC2034,SC2329  # Variables and stubs used by extracted CLI branches.
set -eu
root=${ROOT:-/repo}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cli="$root/scripts/xkeen"
tools="$root/scripts/_xkeen/04_tools/08_tools_balancer"
cron_dir="$work"
cron_file=root
install_dir=/opt/sbin
yellow='' green='' reset=''
eval "$(awk '/^sb_remove_cron\(\) \{/,/^}/' "$tools/02_balancer_control.sh")"
sed -n '/^        -dk)/,/^        ;;/p' "$cli" | sed '1d;$d' > "$work/dk"
grep -q 'opkg remove xkeen' "$work/dk"
smart_clear() { :; }
choice_remove() { :; }
opkg() { return "$opkg_rc"; }
delete_tmp() { touch "$work/cleanup"; }
delete_all() { :; }
sleep() { :; }
printf '* * * * * /opt/sbin/xkeen -sbtx\n* * * * * /opt/sbin/xkeen -sbt\n# keep\n' > "$work/root"
opkg_rc=1
# shellcheck disable=SC1091
( . "$work/dk" ) >/dev/null && exit 1
[ ! -e "$work/cleanup" ]
grep -q sbtx "$work/root"
opkg_rc=0
# shellcheck disable=SC1091
( . "$work/dk" ) >/dev/null
[ "$(cat "$work/root")" = '# keep' ]
[ -e "$work/cleanup" ]
echo 'OK   package failure skips cleanup and success removes both balancer jobs'

(
    # shellcheck disable=SC1091
    . "$root/scripts/_xkeen/03_delete/02_delete_geoipset.sh"
    ru_exclude_ipv4="$work/v4"
    ru_exclude_ipv6="$work/v6"
    ipset() { [ "$1" = list ] || return 1; printf '%s\n' "$sets"; }
    rm() { return "$rm_rc"; }
    sets=geo_exclude
    rm_rc=0
    delete_geoipset_key 2>/dev/null && exit 1
    sets=''
    delete_geoipset_key
    rm_rc=1
    delete_geoipset_key && exit 1
    echo 'OK   GeoIPSET distinguishes missing sets, failed flush and file errors'
)

(
    # shellcheck disable=SC1091
    . "$root/scripts/_xkeen/02_install/07_install_register/03_register_cron.sh"
    initd_cron="$work/S05crond"
    echo old >"$initd_cron"
    printf '# saved /opt/sbin/xkeen -ugi\n* * * * * /opt/sbin/xkeen -ugi\n' >"$work/root"
    mv() { return 1; }
    register_cron_initd && exit 1
    update_cron_geofile_task && exit 1
    [ "$(cat "$initd_cron")" = old ]
    [ "$(wc -l < "$work/root")" -eq 2 ]
    unset -f mv
    update_cron_geofile_task
    [ "$(cat "$work/root")" = '# saved /opt/sbin/xkeen -ugi' ]
    echo 'OK   cron errors propagate and legacy cleanup keeps comments'
)
