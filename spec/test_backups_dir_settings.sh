#!/bin/sh

root=/repo
pass=0
fail=0
work=$(mktemp -d) || exit 1
trap 'rm -rf "$work"' EXIT INT TERM

check() {
    if [ "$2" = "$3" ]; then
        printf 'OK   %s\n' "$1"
        pass=$((pass + 1))
    else
        printf 'FAIL %s: expected [%s], got [%s]\n' "$1" "$3" "$2"
        fail=$((fail + 1))
    fi
}

command -v jq >/dev/null 2>&1 || { echo 'SKIP jq is required'; exit 0; }

common="$root/scripts/_xkeen/01_info/01_info_common.sh"
for fn in backups_dir_settings backups_dir_warn backups_dir_warn_flush; do
    eval "$(sed -n "/^$fn() {/,/^}/p" "$common")"
done
yellow= reset= light_blue=
install_dir=/opt/sbin xkeen_dir=/opt/sbin/.xkeen xkeen_cfg=/opt/etc/xkeen
tmp_dir=/opt/tmp/xkeen log_dir=/opt/var/log/xkeen initd_dir=/opt/etc/init.d
geo_dir=/opt/etc/xray/dat cron_dir=/opt/var/spool/cron/crontabs
mihomo_conf_dir=/opt/etc/mihomo xray_conf_dir=/opt/etc/xray/configs register_dir=/opt/lib/opkg
xkeen_config="$work/xkeen.json"

resolve() {
    printf '%s\n' "$1" > "$xkeen_config"
    _xkeen_json_clean=$1
    backups_dir=/opt/backups
    backups_dir_settings
    printf '%s' "$backups_dir"
}

check 'no setting keeps the default' "$(resolve '{}')" /opt/backups
check 'plain name goes under /opt' "$(resolve '{"xkeen":{"backups_dir":"my_backups"}}')" /opt/my_backups
check 'absolute path is used as is' "$(resolve '{"xkeen":{"backups_dir":"/mnt/usb/backups"}}')" /mnt/usb/backups
check 'duplicate and trailing slashes are normalized' "$(resolve '{"xkeen":{"backups_dir":"//mnt//usb//bk/"}}')" /mnt/usb/bk
check 'non-string value is ignored' "$(resolve '{"xkeen":{"backups_dir":123}}')" /opt/backups
for bad in /tmp /opt /opt/etc /opt/sbin/.xkeen /opt/sbin/.xkeen/x ../x /mnt/../etc 'a b' '/mnt/$HOME/x' '/opt/etc/xkeen'; do
    check "rejected: $bad" "$(resolve "{\"xkeen\":{\"backups_dir\":\"$bad\"}}")" /opt/backups
done
printf '%s\n' '{"xkeen":{"backups_dir":"ok"}}' > "$xkeen_config"
_xkeen_json_clean='{"xkeen":{"backups_dir":"ok"}}'
backups_dir_invalid=stale
backups_dir_settings
check 'valid value clears an earlier reason' "$backups_dir_invalid" ''

# Warning is deferred: loading modules prints nothing, the flush prints once
unset XKEEN_BACKUPS_DIR_PENDING
printf '%s\n' '{"xkeen":{"backups_dir":"/tmp"}}' > "$xkeen_config"
_xkeen_json_clean='{"xkeen":{"backups_dir":"/tmp"}}'
backups_dir=/opt/backups
backups_dir_settings >"$work/load.out" 2>&1
check 'loading settings prints nothing' "$(cat "$work/load.out")" ''
check 'loading settings records the reason' "$([ -n "$backups_dir_invalid" ] && echo yes)" yes
check 'flush without a pending flag prints nothing' "$(backups_dir_warn_flush 2>&1)" ''
backups_dir_warn; backups_dir_warn
check 'warn only sets the pending flag' "$XKEEN_BACKUPS_DIR_PENDING" 1
out=$(backups_dir_warn_flush 2>&1)
check 'flush prints one warning' "$(printf '%s\n' "$out" | grep -c 'backups_dir')" 1
check 'flush mentions the fallback directory' "$(printf '%s' "$out" | grep -c '/opt/backups')" 1
backups_dir_warn_flush >/dev/null 2>&1
check 'flush clears the pending flag' "${XKEEN_BACKUPS_DIR_PENDING:-}" ''
check 'second flush is silent' "$(backups_dir_warn_flush 2>&1)" ''

# A valid setting never produces a warning
printf '%s\n' '{"xkeen":{"backups_dir":"fine"}}' > "$xkeen_config"
_xkeen_json_clean='{"xkeen":{"backups_dir":"fine"}}'
backups_dir=/opt/backups; backups_dir_settings; backups_dir_warn
check 'valid setting does not set the pending flag' "${XKEEN_BACKUPS_DIR_PENDING:-}" ''

printf '\n=== passed: %s, failed: %s ===\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
