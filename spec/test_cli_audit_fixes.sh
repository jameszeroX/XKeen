#!/bin/sh
# Регрессионные тесты для PR: CLI parsing, exit codes, jc_set_path, system/storage checks.

REPO="${XKEEN_REPO:-/repo}"
[ -d "$REPO/scripts" ] || REPO="$(cd "$(dirname "$0")/.." && pwd)"

pass=0; fail=0
check() {
    if [ "$2" = "$3" ]; then
        printf 'OK   %s\n' "$1"; pass=$((pass + 1))
    else
        printf 'FAIL %s\n       ожидалось [%s]\n       получено  [%s]\n' "$1" "$3" "$2"; fail=$((fail + 1))
    fi
}

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

COMMON_SRC="$REPO/scripts/_xkeen/01_info/01_info_common.sh"
STORAGE_SRC="$REPO/scripts/_xkeen/05_tests/03_tests_storage.sh"
SYS_SRC="$REPO/scripts/_xkeen/05_tests/01_tests_system.sh"
ROUTER_SRC="$REPO/scripts/_xkeen/01_info/08_info_router.sh"
CONSOLE_SRC="$REPO/scripts/_xkeen/01_info/06_info_console.sh"
XKEEN_SRC="$REPO/scripts/xkeen"

# 1. jc_set_path игнорирует строковое значение "xray" перед объектом "xray"
d="$WORK/t01"; mkdir -p "$d"
cat > "$d/xkeen.json" <<'EOF'
{
  "xkeen": {
    "core": "xray",
    "xray": {
      "speed_balancer": {
        "enabled": false
      }
    }
  }
}
EOF
out=$(
    . "$COMMON_SRC" 2>/dev/null
    jc_set_path "xkeen.xray.speed_balancer.enabled" "true" "$d/xkeen.json"
)
rc=$?
val=$(printf '%s\n' "$out" | grep -c '"enabled": true')
check "jc_set_path: корректно обновляет вложенный ключ при совпадении со значением выше" "$rc:$val" "0:1"

# 2. check_health делает exit 1 при битом curl и провале _ensure_installed_packages
out=$(
    . "$SYS_SRC"
    green=""; red=""; yellow=""; reset=""
    command() { [ "$2" = "curl" ] && return 1; builtin command "$@"; }
    _load_packages_info() { :; }
    _ensure_installed_packages() { return 1; }
    check_health >/dev/null 2>&1
    echo "SHOULD_NOT_REACH"
)
check "check_health: завершает скрипт через exit 1 при сбое curl/packages" "$out" ""

# 3. scripts/xkeen сохраняет xkeen_rc=1 для -xtest/-cfd и -cfd не съедает аргумент
branch_xtest=$(awk '/^        -xtest\)/,/^        ;;/' "$XKEEN_SRC")
branch_cfd=$(awk '/^        -cfd\)/,/^        ;;/' "$XKEEN_SRC")
res=$(
    xkeen_rc=0
    core_conf_test() { return 1; }
    check_file_descriptors() { return 1; }
    smart_clear() { :; }
    set -- -xtest -cfd on -status
    reached=""
    while [ $# -gt 0 ]; do
        eval "case \"\$1\" in
$branch_xtest
$branch_cfd
            *) reached=\"\${reached}\$1 \" ;;
        esac"
        shift
    done
    echo "$xkeen_rc:$reached"
)
check "scripts/xkeen: -xtest/-cfd выставляют xkeen_rc=1 и -cfd не съедает 'on'" "$res" "1:on -status "

# 4. check_free_space корректно парсит перенесённую строку df -m
out=$(
    df() {
        printf 'Filesystem           1M-blocks      Used Available Use%% Mounted on\n'
        printf '/dev/disk/by-uuid/12345678-90ab-cdef-1234-567890abcdef\n'
        printf '                         10240      1024      9216  10%% /opt\n'
    }
    target_dir="/opt"; xray_free_space=35
    green=""; red=""; yellow=""; light_blue=""; reset=""
    set_core_title() { core_title="Xray"; }
    . "$STORAGE_SRC"
    check_free_space xray; echo $?
)
check "check_free_space: парсит перенесённую строку df -m (9216 MB >= 35 MB)" "$out" "0"

# 5. 06_info_console.sh: точные grep для cron и opkg/status
d="$WORK/t05"; mkdir -p "$d"
echo "# August backup job" > "$d/root"
printf 'Package: xkeen-ui\nStatus: install ok installed\n' > "$d/status"
res=$(
    cron_dir="$d"; cron_file="root"; status_file="$d/status"; register_dir="$d"; install_dir="/opt/sbin"
    green=""; red=""; yellow=""; reset=""
    . "$CONSOLE_SRC"
    g_err=$(logs_delete_cron_geofile_info_console 2>&1 | grep -c "не удалена")
    x_err=$(logs_delete_register_xkeen_info_console 2>&1 | grep -c "пакета xkeen обнаружена в")
    echo "$g_err:$x_err"
)
check "06_info_console: нет ложных срабатываний на '# August' и 'Package: xkeen-ui'" "$res" "0:0"

# 6. info_cpu фильтрует noarch и Architecture: all
d="$WORK/t06"; mkdir -p "$d"
printf 'Package: ca-bundle\nArchitecture: all\n\nPackage: busybox\nArchitecture: aarch64-3.10\n' > "$d/status"
res=$(
    status_file="$d/status"
    opkg() { printf 'arch noarch 1\narch all 1\narch aarch64-3.10 10\n'; }
    . "$ROUTER_SRC"
    info_cpu >/dev/null 2>&1
    echo "$architecture:$status_architecture"
)
check "info_cpu: пропускает noarch и Architecture: all" "$res" "arm64-v8a:aarch64-3.10"

printf '\n=== пройдено: %s, провалено: %s ===\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
