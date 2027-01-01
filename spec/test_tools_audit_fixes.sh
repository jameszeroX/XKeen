#!/bin/sh
# Регрессионные тесты для PR: downloaders, geoipset traps/rc, cron delete, backups, choice_geodata, balancer.

REPO="${XKEEN_REPO:-/repo}"
. "$REPO/scripts/_xkeen/01_info/10_info_cron_lock.sh"
[ -d "$REPO/scripts" ] || REPO="$(cd "$(dirname "$0")/.." && pwd)"

pass=0; fail=0
check() {
    if [ "$2" = "$3" ]; then
        printf 'OK   %s\n' "$1"; pass=$((pass + 1))
    else
        printf 'FAIL %s\n       ожидалось [%s]\n       получено  [%s]\n' "$1" "$3" "$2"; fail=$((fail + 1))
    fi
}

extract_fn() {
    awk "/^${2}\\(\\) \\{/,/^\\}/" "$1"
}

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

FETCH_SRC="$REPO/scripts/_xkeen/04_tools/07_tools_downloaders/00_fetch_with_mirrors.sh"
GEOIPSET_SRC="$REPO/scripts/_xkeen/02_install/05_install_geoipset.sh"
DELCRON_SRC="$REPO/scripts/_xkeen/03_delete/03_delete_cron.sh"
BCK_XRAY_SRC="$REPO/scripts/_xkeen/04_tools/06_tools_backups/02_backups_configs_xray.sh"
BAL_CTRL_SRC="$REPO/scripts/_xkeen/04_tools/08_tools_balancer/02_balancer_control.sh"
CHOICE_GEO_SRC="$REPO/scripts/_xkeen/04_tools/05_tools_choice/03_choice_geofile.sh"

# 1. _download_and_validate_loop пропускает файлы < 24KB при известном expected_size
d="$WORK/t01"; mkdir -p "$d"
dd if=/dev/zero bs=4096 count=1 of="$d/src.dat" 2>/dev/null
rc=$(
    _xkeen_secure_rundir() { echo "$d"; }
    . "$FETCH_SRC"
    _mirror_order() { printf '\n'; }
    _mirror_cache_write() { :; }
    _mirror_cache="$d/mcache"
    curl_with_timeout() {
        while [ $# -gt 0 ]; do
            if [ "$1" = "-o" ]; then cp "$d/src.dat" "$2"; return 0; fi
            shift
        done
        return 0
    }
    retries_download=1
    _download_and_validate_loop "https://example.com/small.dat" "$d/out.dat" 4096 "" "small.dat" >/dev/null 2>&1
    echo $?
)
check "_download_and_validate_loop: принимает валидный файл 4096B при expected_size=4096" "$rc" "0"

# 2. _get_expected_size не берёт Content-Length из 302 редиректа при chunked 200 OK
d="$WORK/t02"; mkdir -p "$d"
sz=$(
    _xkeen_secure_rundir() { echo "$d"; }
    . "$FETCH_SRC"
    _mirror_order() { printf '\n'; }
    _mirror_cache_write() { :; }
    _mirror_cache="$d/mcache"
    curl_with_timeout() {
        printf 'HTTP/1.1 302 Found\r\nLocation: https://cdn.example.com/f\r\nContent-Length: 154\r\n\r\nHTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\n\r\n'
    }
    _get_expected_size "https://github.com/test/file.dat"
)
check "_get_expected_size: игнорирует Content-Length из 302 при chunked 200" "$sz" ""

# 3. load_geoipset сохраняет родительский EXIT trap и возвращает rc=1 при сбое ipset restore
d="$WORK/t03"; mkdir -p "$d"
echo "1.2.3.0/24" > "$d/ru.lst"
res=$(
    . "$GEOIPSET_SRC"
    _xkeen_secure_rundir() { echo "$d"; }
    ipset() { [ "$1" = "restore" ] && return 1; return 0; }
    trap 'echo GLOBAL_TRAP_OK' EXIT
    load_geoipset test_set "$d/ru.lst" inet >/dev/null 2>&1
    echo "RC=$?"
)
lrc=$(printf '%s\n' "$res" | awk -F= '/^RC=/{print $2}')
has_trap=$(printf '%s\n' "$res" | grep -c 'GLOBAL_TRAP_OK')
check "load_geoipset: сохраняет EXIT trap родителя и возвращает rc=1 при сбое restore" "$lrc:$has_trap" "1:1"

# 4. delete_cron_geofile не оставляет root.tmp и сохраняет чужие задачи
d="$WORK/t04"; mkdir -p "$d"
printf '0 3 * * * /opt/sbin/xkeen -ug\n0 4 * * * /usr/bin/myjob\n' > "$d/root"
(
    cron_dir="$d"; cron_file="root"; install_dir="/opt/sbin"
    . "$DELCRON_SRC"
    delete_cron_geofile
)
has_tmp=0; [ -f "$d/root.tmp" ] && has_tmp=1
has_myjob=$(grep -c 'myjob' "$d/root")
check "delete_cron_geofile: не оставляет root.tmp и сохраняет чужие задачи" "$has_tmp:$has_myjob" "0:1"

# 5. restore_backup_configs_xray создаёт родительский каталог
d="$WORK/t05"; mkdir -p "$d/backups/2026-12-24_configs_xray"
echo '{}' > "$d/backups/2026-12-24_configs_xray/01_log.json"
rc=$(
    backups_dir="$d/backups"; xray_conf_dir="$d/new_parent/configs"
    green=""; red=""; yellow=""; reset=""
    . "$BCK_XRAY_SRC"
    restore_backup_configs_xray >/dev/null 2>&1
    echo $?
)
check "restore_backup_configs_xray: восстанавливает при отсутствии родителя" "$rc:$([ -f "$d/new_parent/configs/01_log.json" ] && echo 1 || echo 0)" "0:1"

# 6. sb_disable_locked успешно отключает балансировщик при остановленном Xray
d="$WORK/t06"; mkdir -p "$d"
echo "node1" > "$d/.sb_pinned"
rc=$(
    sb_api_addr="127.0.0.1:10085"; sb_balancer="proxy-bal"; sb_pin_file="$d/.sb_pinned"
    green=""; red=""; yellow=""; reset=""
    speed_balancer_settings() { sb_enabled="true"; }
    pidof() { return 1; }
    xray() { return 1; }
    sb_pin_clear() { rm -f "$sb_pin_file"; }
    sb_remove_cron() { echo "REMOVED" > "$d/cron_removed"; }
    sb_write_setting() { echo "$1=$2" > "$d/setting"; }
    eval "$(extract_fn "$BAL_CTRL_SRC" sb_disable_locked)"
    sb_disable_locked >/dev/null 2>&1
    echo $?
)
check "sb_disable_locked: отключает балансировщик при остановленном Xray" "$rc:$(cat "$d/setting" 2>/dev/null)" "0:enabled=false"

# 7. sb_remove_cron удаляет -sbt и sb_cron_installed игнорирует комментарии
d="$WORK/t07"; mkdir -p "$d"
printf '*/15 * * * * /opt/sbin/xkeen -sbt\n# * * * * * /opt/sbin/xkeen -sbtx\n' > "$d/root"
res=$(
    cron_dir="$d"; cron_file="root"; install_dir="/opt/sbin"
    eval "$(extract_fn "$BAL_CTRL_SRC" sb_remove_cron)"
    eval "$(extract_fn "$BAL_CTRL_SRC" sb_cron_installed)"
    sb_remove_cron
    sb_cron_installed; echo $?
)
left_sbt=$(grep -c -- '-sbt$' "$d/root")
check "sb_remove_cron / sb_cron_installed: чистит легаси -sbt и игнорирует #комментарии" "$res:$left_sbt" "1:0"

# 8. choice_geodata принимает '3,4'
err_comma=$(
    green=""; red=""; yellow=""; reset=""
    . "$CHOICE_GEO_SRC"
    printf '3,4\n' | choice_geodata 2>&1 | grep -c "Некорректный ввод"
)
check "choice_geodata: принимает ввод через запятую '3,4'" "$err_comma" "0"

printf '\n=== пройдено: %s, провалено: %s ===\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
