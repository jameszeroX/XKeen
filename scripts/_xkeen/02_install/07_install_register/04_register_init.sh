#!/bin/sh

# Информация о службе: Запуск / Остановка XKeen

# Окружение
PATH="/opt/bin:/opt/sbin:/sbin:/bin:/usr/sbin:/usr/bin"

# Цвета
green=$(printf '\033[92m')
red=$(printf '\033[91m')
yellow=$(printf '\033[93m')
light_blue=$(printf '\033[96m')
reset=$(printf '\033[0m')

# Имена
name_client="xray"
name_app="XKeen"
name_policy="xkeen"
name_policy_full="xkeen_full"
name_profile="xkeen"
name_chain="xkeen"
name_ipset_deny_mac="xkeen_deny_mac"

case "$name_client" in
    xray)   core_title="Xray" ;;
    mihomo) core_title="Mihomo" ;;
    *)      core_title="$name_client" ;;
esac

# Директории
[ -r /proc/sys/kernel/osrelease ] && read -r _uname_r < /proc/sys/kernel/osrelease || _uname_r="$(uname -r)"
directory_os_modules="/lib/modules/$_uname_r"
directory_user_modules="/opt/lib/modules"
directory_opkg_modules="/opt/lib/system-modules/$_uname_r"
directory_system_modules="/lib/system-modules/$_uname_r"
directory_configs_app="/opt/etc/$name_client"
directory_xray_config="$directory_configs_app/configs"
directory_xray_asset="$directory_configs_app/dat"
log_dir="/opt/var/log"
xkeen_cfg="/opt/etc/xkeen"
ipset_cfg="$xkeen_cfg/ipset"
install_dir="/opt/sbin"

# Файлы
file_netfilter_hook="/opt/etc/ndm/netfilter.d/proxy.sh"
file_schedule_hook="/opt/etc/ndm/schedule.d/00-xkeen-hotspot-sync.sh"
log_access="$log_dir/$name_client/access.log"
log_error="$log_dir/$name_client/error.log"
mihomo_config="$directory_configs_app/config.yaml"
file_port_proxying="$xkeen_cfg/port_proxying.lst"
file_port_exclude="$xkeen_cfg/port_exclude.lst"
file_ip_exclude="$xkeen_cfg/ip_exclude.lst"
xkeen_config="$xkeen_cfg/xkeen.json"
file_pid_fd="/var/run/xkeen_fd.pid"
file_ca="/opt/etc/ssl/certs/ca-certificates.crt"
ru_exclude_ipv4="$ipset_cfg/ru_exclude_ipv4.lst"
ru_exclude_ipv6="$ipset_cfg/ru_exclude_ipv6.lst"
ru_override="$ipset_cfg/ru_exclude_override.lst"

# URL
url_server="127.0.0.1:79"
url_policy="rci/show/ip/policy"
url_keenetic_port="rci/ip/http/ssl"
url_redirect_port="rci/ip/static"
url_hotspot="rci/show/ip/hotspot"
url_prefixes="rci/show/ipv6/prefixes"

# Настройки правил iptables
table_id="111"
table_mark="0x111"
table_redirect="nat"
table_tproxy="mangle"
comment_tag="xkeen_rule"
comment="-m comment --comment $comment_tag"
allow_noisp="off"

# DSCP-метки
dscp_enable="on"
dscp_force_proxy_tag="force-proxy"
dscp_force_proxy="61"
dscp_exclude="62"
dscp_proxy="63"

# Форсировать трафик с fake-ip диапазона в XKeen
fakeip_redirect="off"
fakeip_range="198.18.0.0/15"

ipv4_proxy="127.0.0.1"
ipv4_exclude="0.0.0.0/8 10.0.0.0/8 100.64.0.0/10 127.0.0.0/8 169.254.0.0/16 172.16.0.0/12 192.168.0.0/16 224.0.0.0/4 255.255.255.255 78.47.125.180 198.51.100.11 198.51.100.37"
ipv6_proxy="::1"
ipv6_exclude="::/128 ::1/128 64:ff9b::/96 2001::/32 2002::/16 fc00::/7 ff00::/8 fe80::/10 2001:2:7847:1251:feee:ed78:4712:5180 2001:2::c633:640b 2001:2::c633:6425"

# Перехват DNS в прокси
proxy_dns="off"
port_dns="53"

# Проксирование трафика Entware
proxy_router="off"
# Cовместимость проксирования Entware с nfqws2
nfqws_mark="0x40000000"

# Строгая PBR-проверка mark / routing-mark
pbr_strict="off"

# Настройки запуска
start_verbose="on"
start_attempts=10
start_auto="on"
start_delay=20
init_delay=10

# Контроль файловых дескрипторов
check_fd="off"
arm64_fd=40000
other_fd=10000
delay_fd=60

# Поддержка IPv6
ipv6_support="on"

## Расширенные сообщения запуска
extended_msg="off"

## Резервное копирование XKeen при обновлении
backup="on"

## Клиенты под своими IP в журнале AdGuard Home
aghfix="off"
aghport="53"
custom_mark=""

if [ "$dscp_enable" = "off" ]; then
    dscp_force_proxy=""
    dscp_exclude=""
    dscp_proxy=""
fi

# Самодостаточный журнал службы (без подгрузки внешних модулей из .xkeen).
_xkeen_journal() {
    local config="$1" dir="$2" tag="$3" level="$4" msg="$5" stamp="" opts="syslog notice 1024"
    if [ -e "$config" ] || [ -L "$config" ]; then
        [ -f "$config" ] && [ -r "$config" ] || return 0
        stamp=$(stat -t "$config" 2>/dev/null || :)
        if [ -n "$stamp" ] && [ "${_xk_j_key:-}" = "$config:$stamp" ] && [ -n "${_xk_j_opts:-}" ]; then
            opts="$_xk_j_opts"
        else
            opts=$(awk '{s="";i=1;n=length($0);q=0;e=0;while(i<=n){c=substr($0,i,1);if(b){if(c=="*"&&substr($0,i+1,1)=="/"){b=0;i+=2}else i++;continue}if(q){s=s c;if(e)e=0;else if(c=="\\")e=1;else if(c=="\"")q=0;i++;continue}if(c=="\""){q=1;s=s c;i++;continue}if(c=="/"&&substr($0,i+1,1)=="*"){b=1;i+=2;continue}if(c=="/"&&substr($0,i+1,1)=="/")break;s=s c;i++}print s}' "$config" | jq -ser '
                if length != 1 then error("cfg") else .[0].xkeen end |
                if type != "object" or (has("logging") | not) or (.logging | type != "object") then {} else .logging end |
                (.mode as $m | if ($m=="file" or $m=="off" or $m=="syslog") then $m else "syslog" end) as $mode |
                (.level as $l | if ($l=="notice" or $l=="warn" or $l=="err") then $l else "notice" end) as $level |
                (.max_kb as $k | if ($k|type=="number" and .>=1 and .<=10240 and floor==.) then $k else 1024 end) as $max_kb |
                "\($mode) \($level) \($max_kb)"
            ' 2>/dev/null) || opts="syslog notice 1024"
            _xk_j_key="${stamp:+$config:$stamp}"
            _xk_j_opts="$opts"
        fi
    fi
    set -- $opts
    case "$2:$level" in err:err|warn:warn|warn:err|notice:*) ;; *) return 0 ;; esac
    case "$1" in
        syslog) logger -p "$level" -t "$tag" "$msg" || : ;;
        file) (
            umask 077
            limit=$(($3 * 1024))
            [ ! -L "$dir" ] || exit 1
            [ -d "$dir" ] || mkdir -m 700 "$dir" || exit 1
            ls -ldn "$dir" | awk '$1=="drwx------" && $3==0 {ok=1} END {exit !ok}' || {
                ls -ldn "$dir" | awk '$1~/^d/ && $3==0 {ok=1} END {exit !ok}' && chmod 700 "$dir" || exit 1
            }
            file="$dir/service.log"
            lock="$dir/.writer"
            [ "$dir" = "${log_dir:-/opt/var/log}/xkeen" ] && [ -d /tmp/.xkeen ] && [ ! -L /tmp/.xkeen ] && lock=/tmp/.xkeen/journal.writer
            attempt=0
            while ! mkdir "$lock" 2>/dev/null; do
                attempt=$((attempt + 1))
                [ "$attempt" -lt 4 ] || exit 1
                [ "$attempt" -eq 2 ] && [ -d "$lock" ] && [ ! -L "$lock" ] && [ -n "$(find "$lock" -prune -mmin +1 2>/dev/null)" ] && rmdir "$lock" 2>/dev/null
                usleep 50000 2>/dev/null || :
            done
            trap 'rmdir "$lock"' EXIT
            trap 'exit 1' HUP INT TERM
            for t in "$file" "$file.1"; do
                [ ! -L "$t" ] || exit 1
                [ ! -e "$t" ] || { [ -f "$t" ] && ls -ldn "$t" | awk '$1=="-rw-------" && $2==1 && $3==0 {ok=1} END {exit !ok}'; } || exit 1
            done
            LC_ALL=C; export LC_ALL
            line="$(date '+%Y-%m-%dT%H:%M:%S%z') [$level] [$(printf '%s' "$tag" | tr '\r\n' '  ')] $(printf '%s' "$msg" | tr '\r\n' '  ')"
            bytes=$(printf '%s\n' "$line" | wc -c)
            [ "$bytes" -le "$limit" ] || exit 1
            if [ -f "$file" ]; then
                size=$(wc -c < "$file") || exit 1
                [ "$((size + bytes))" -gt "$limit" ] && { mv -f "$file" "$file.1" || exit 1; }
            fi
            printf '%s\n' "$line" >> "$file"
        ) 2>/dev/null || : ;;
    esac
}

# Функция журналирования
log_router() {
    _xkeen_journal "$xkeen_config" "$log_dir/xkeen" "$name_app" "$1" "$2"
}

# Сообщения начинаются с пустой строки и не заканчиваются ею. Если выводилось
# хотя бы одно сообщение, перед дальнейшим выводом (старт прокси-клиента)
# flush_warn_gap добавляет одну разделяющую пустую строку.
_warn_gap=""
log_info_terminal() { _warn_gap=1; echo -e "\n${green}Информация${reset}: $1" >&2; }
log_warning_terminal() { _warn_gap=1; echo -e "\n${yellow}Предупреждение${reset}: $1" >&2; }
flush_warn_gap() { [ -n "$_warn_gap" ] && echo; _warn_gap=""; return 0; }
log_error_terminal() { echo -e "\n${red}Ошибка${reset}: $1" >&2; exit 1; }

_xkeen_esc() {
    printf '%s' "$1" | sed 's/\\/\\\\/g'
}

# Runtime state must stay in tmpfs, but must never be created in a
# world-writable location.  Recreate a squatted or incorrectly-modeled dir.
_xkeen_secure_rundir() {
    d="/tmp/.xkeen"
    if [ -e "$d" ] && [ ! -d "$d" ]; then
        rm -f "$d" 2>/dev/null
    fi
    if [ -d "$d" ]; then
        set -- $(ls -ldn "$d" 2>/dev/null)
        mode="${1%[.+]}"
        owner="$3"
        if [ "$owner" != "0" ] || [ "$mode" != "drwx------" ]; then
            rm -rf "$d" 2>/dev/null
        else
            # Каталог уже существовал и прошёл проверку owner/mode —
            # chmod не нужен, права и так верны.
            printf '%s' "$d"
            return 0
        fi
    fi
    [ -d "$d" ] || mkdir -m 700 "$d" 2>/dev/null || return 1
    chmod 700 "$d" 2>/dev/null || return 1
    printf '%s' "$d"
}
if ! xkeen_rundir=$(_xkeen_secure_rundir); then
    case "$1" in
        stop|status)
            xkeen_rundir="/tmp/.xkeen-unavailable"
            log_router "warn" "Недоступен runtime-каталог; продолжаем $1 без runtime-state"
            ;;
        *)
            exit 1
            ;;
    esac
fi

# ── Ранний диспетчер ────────────────────────────────────────────────────────
# sh разбирает и исполняет файл команда за командой: всё, что расположено
# ниже, НЕ читается и НЕ разбирается, если здесь вызван exit. Поэтому
# start без аргумента (обычный запуск из init.d: лишь порождает фоновый
# cold_start) и status обрабатываются здесь, не платя за разбор ~4000 строк
# и за чтение xkeen.json. Остальные команды идут дальше обычным путём.

# Проверка обязательных утилит (builtin command -v, без форков)
utils="jq curl grep awk sed ipset ip killall"
[ "$name_client" = "mihomo" ] && utils="$utils yq"
for cmd in $utils; do
    command -v "$cmd" >/dev/null 2>&1 || log_error_terminal "Не найдена необходимая утилита: ${yellow}$cmd${reset}"
done

# Проверка статуса прокси-клиента
proxy_pids() {
    if [ "$name_client" != "xray" ]; then
        pidof "$name_client"
        return
    fi
    for _proxy_pid in $(pidof "$name_client"); do
        if tr '\000' '\n' 2>/dev/null < "/proc/$_proxy_pid/cmdline" | awk '
            NR == 2 { command = $0 }
            /^--?(test|dump)(=true)?$/ { oneshot = 1 }
            END {
                running = NR == 1 || command == "run" || (command ~ /^-/ && command !~ /^--?(h|help|version)$/)
                exit !(running && !oneshot)
            }
        '; then
            printf '%s\n' "$_proxy_pid"
        fi
    done
}

proxy_status() { [ -n "$(proxy_pids)" ]; }

# Снятие брошенного lock. flock опционален; без него используется mkdir.
# Пустой pid и старый .reap проверяются по возрасту, а не короткой паузе.
_lock_reap() {
    local dir="$1" pid="$2" _lr_flock="" _lr_f
    case "$pid" in
        '') ;;
        0|*[!0-9]*) return 1 ;;
    esac
    for _lr_f in /opt/bin/flock /usr/bin/flock /bin/flock; do
        [ -x "$_lr_f" ] && { _lr_flock="$_lr_f"; break; }
    done
    (
        if [ -n "$_lr_flock" ]; then
            "$_lr_flock" -n 9 || exit 1
        elif mkdir "$dir.reap" 2>/dev/null; then
            trap 'rmdir "$dir.reap" 2>/dev/null' EXIT
        else
            [ -z "$(find "$dir.reap" -prune -mmin +1 2>/dev/null)" ] || rmdir "$dir.reap" 2>/dev/null
            exit 1
        fi
        owner=$(cat "$dir/pid" 2>/dev/null)
        [ "$owner" = "$pid" ] || exit 1
        if [ -z "$pid" ]; then
            [ -n "$(find "$dir" -prune -mmin +1 2>/dev/null)" ] || exit 1
        else
            ! kill -0 "$pid" 2>/dev/null || exit 1
        fi
        rm -rf "$dir"
    ) 9>>"$dir.flock"
}

_lock_drop() {
    local owner=""
    read -r owner < "$1/pid" || [ -n "$owner" ] || return 1
    [ "$owner" = "$2" ] || return 1
    rm -rf "$1"
}

# Атомарный single-instance guard на cold_start. mkdir — POSIX-атомарен,
# единственный надёжный lock в busybox-ash без flock. Закрывает гонку
# повторного S05xkeen start от NDM (fs.d + init.d + reconnect-триггеры).
# Flag-файл xkeen_coldstart.lock сохранён для совместимости с условиями
# подавления логов в proxy_start/proxy_stop ("[ -f lock ] || log_router").
# PID владельца записывает _set_coldstart_pid после `nohup cold_start &` —
# текущий $$ это caller (S05xkeen start), который завершается сразу;
# проверка живости должна идти по PID фонового cold_start ($!).
_acquire_coldstart_guard() {
    if ! mkdir "$xkeen_rundir/coldstart.lock.d" 2>/dev/null; then
        _gpid=$(cat "$xkeen_rundir/coldstart.lock.d/pid" 2>/dev/null)
        if [ -z "$_gpid" ]; then
            usleep 100000 2>/dev/null || sleep 1
            _gpid=$(cat "$xkeen_rundir/coldstart.lock.d/pid" 2>/dev/null)
        fi
        if [ -n "$_gpid" ] && kill -0 "$_gpid" 2>/dev/null; then
            return 1
        fi
        # Проверка владельца и удаление должны идти под одним замком: иначе
        # между ними другой процесс успевает занять каталог, и мы сносим его.
        # Второй вызов нужен без flock: первый мог лишь убрать брошенный .reap,
        # а повторного автозапуска может не быть. Каталог исчез сам (его снял
        # release) — guard свободен, занимаем.
        _lock_reap "$xkeen_rundir/coldstart.lock.d" "$_gpid" ||
            _lock_reap "$xkeen_rundir/coldstart.lock.d" "$_gpid" ||
            [ ! -d "$xkeen_rundir/coldstart.lock.d" ] || return 1
        mkdir "$xkeen_rundir/coldstart.lock.d" 2>/dev/null || return 1
    fi
    printf '%s\n' "$$" > "$xkeen_rundir/coldstart.lock.d/pid" || { rm -rf "$xkeen_rundir/coldstart.lock.d"; return 1; }
    : > "$xkeen_rundir/coldstart.lock"
    return 0
}

_set_coldstart_pid() {
    [ -d "$xkeen_rundir/coldstart.lock.d" ] || return 0
    printf '%s\n' "$1" > "$xkeen_rundir/coldstart.lock.d/pid"
}

_xkeen_create_ext_ipsets() {
    ipset list -n ext_exclude >/dev/null 2>&1 || ipset create ext_exclude hash:ip family inet -exist
    ipset list -n ext_exclude6 >/dev/null 2>&1 || ipset create ext_exclude6 hash:ip family inet6 -exist
}

cmd_status() {
    if proxy_status; then
        mode_proxy=""
        if [ -f "$file_netfilter_hook" ]; then
            mode_proxy=$(awk '/^mode_proxy=/{ v = $0; sub(/^mode_proxy=/, "", v); gsub(/['\''"]/, "", v); print v; exit }' "$file_netfilter_hook" 2>/dev/null)
        fi
        case "$mode_proxy" in
            TProxy|Redirect|Hybrid) ;;
            *) mode_proxy="Other" ;;
        esac
        [ -z "$mode_proxy" ] && mode_proxy="Other"
        echo -e "  ${yellow}XKeen${reset} ${green}запущен${reset} в режиме ${light_blue}$mode_proxy${reset} на ядре ${yellow}$core_title${reset}"
        return 0
    fi
    echo -e "  ${yellow}XKeen${reset} ${red}не запущен${reset}"
    return 1
}

case "$1" in
    start)
        if [ -z "$2" ]; then
            _xkeen_create_ext_ipsets
            [ "$start_auto" != "on" ] && exit 0
            # Атомарный guard ДО spawn — повторный S05xkeen start от
            # NDM (fs.d / init.d / reconnect) увидит каталог и выйдет.
            _acquire_coldstart_guard || exit 0
            log_router "notice" "Подготовка к запуску XKeen"
            nohup "$0" cold_start >/dev/null 2>&1 &
            # PID фонового cold_start — caller ($$) умрёт через exit 0,
            # а живость guard'а проверяется именно по этому PID.
            _set_coldstart_pid "$!"
            exit 0
        fi
        ;;
    status)
        cmd_status
        exit $?
        ;;
esac

# Дубль функции из 01_info_common.sh: этот файл побайтово копируется в
# init.d/S05xkeen и модули не подключает, поэтому правки нужны в обоих местах.
# Обоснование разбора состоянием — там же.
strip_json_comments() {
    awk '
    {
        line = ""; i = 1; n = length($0); instr = 0; esc = 0
        while (i <= n) {
            c = substr($0, i, 1)
            if (inblk) {
                if (c == "*" && substr($0, i + 1, 1) == "/") { inblk = 0; i += 2 } else i++
                continue
            }
            if (instr) {
                line = line c
                if (esc) esc = 0
                else if (c == "\\") esc = 1
                else if (c == "\"") instr = 0
                i++
                continue
            }
            if (c == "\"") { instr = 1; line = line c; i++; continue }
            if (c == "/" && substr($0, i + 1, 1) == "*") { inblk = 1; i += 2; continue }
            if (c == "/" && substr($0, i + 1, 1) == "/") break
            line = line c; i++
        }
        print line
    }' "$@"
}

# Кэш разобранного xkeen.json на время одного запуска процесса: файл за
# время работы S05xkeen не меняется, поэтому strip_json_comments достаточно
# выполнить один раз, а не при каждом обращении к xkeen.json.
_xkeen_json_cache=""
_xkeen_json_cache_set=0
_xkeen_cached_json() {
    [ "$_xkeen_json_cache_set" = 1 ] && { printf '%s' "$_xkeen_json_cache"; return; }
    _xkeen_json_cache=$(strip_json_comments "$xkeen_config")
    _xkeen_json_cache_set=1
    printf '%s' "$_xkeen_json_cache"
}
# Прогреваем кэш бэровым (не в $()/пайпе) вызовом: все обращения к
# _xkeen_cached_json ниже идут через $(...) или пайп, а это отдельный
# subshell — переменные, выставленные внутри него, наружу не попадают.
# Без этого прогрева каждый вызов ниже видел бы _xkeen_json_cache_set=0
# из родительского процесса и заново форкал strip_json_comments.
[ -f "$xkeen_config" ] && _xkeen_cached_json >/dev/null 2>&1

# Fail closed is deliberately opt-in.  Old configurations remain fail-open.
keep_killswitch="off"

# Пользовательские имена встроенных политик XKeen.
#   .xkeen.policy_name       - имя основной политики      (по умолчанию "xkeen")
#   .xkeen.policy_full_name  - имя политики full-проксирования (по умолчанию "xkeen_full")
# Прочитанные значения: name_policy_custom / name_policy_full_custom.
# Ключ отсутствует, пуст или некорректен -> остаётся значение по умолчанию.
# Предупреждения копятся в _policy_name_warn и выводятся из proxy_start.
_policy_name_warn=""

# Допустимое имя: не пустое, без '|' (разделитель в user_policies)
# и без управляющих символов (в т.ч. перевода строки).
_is_valid_policy_name() {
    [ -n "$1" ] || return 1
    case "$1" in
        *"|"*|*\\*) return 1 ;;
    esac
    [ "$(printf '%s' "$1" | tr -d '\000-\037\177')" = "$1" ]
}

# Обрабатывает сырое значение ключа .xkeen.<$1>, переданное в $2 в том виде,
# в каком его отдаёт jq: "" (нет ключа) / "x:" (не строка) / "s:<значение>".
# Результат — в _lpn_result ("" = не задан/некорректен).
# Вызывать без $(...), иначе _policy_name_warn теряется в subshell.
_apply_policy_name_raw() {
    _lpn_result=""
    _lpn_raw=$2
    case "$_lpn_raw" in
        "") return 0 ;;
        "x:")
            _policy_name_warn="${_policy_name_warn}
  Параметр '${yellow}$1${reset}' в xkeen.json должен быть строкой, используется значение по умолчанию"
            return 0
            ;;
    esac
    _lpn_val=${_lpn_raw#s:}
    _lpn_val=$(printf '%s' "$_lpn_val" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
    [ -n "$_lpn_val" ] || return 0
    if ! _is_valid_policy_name "$_lpn_val"; then
        _policy_name_warn="${_policy_name_warn}
  Параметр '${yellow}$1${reset}' в xkeen.json содержит недопустимое имя (символ '|' или управляющие символы), используется значение по умолчанию"
        return 0
    fi
    _lpn_result="$_lpn_val"
}

# killswitch, оба имени политик и rci_token читаются из xkeen.json ОДНИМ
# запуском jq (раньше — три; jq стартует с медленного накопителя и стоит дорого).
# jq отдаёт значения через @sh, поэтому eval безопасен для любого содержимого.
# Ошибка jq (битый JSON, .xkeen не объект) = пустой вывод = значения по умолчанию,
# как и раньше.
load_json_settings() {
    rci_token=""
    killswitch="off"
    fakeip_redirect="off"
    _policy_name_warn=""
    name_policy_custom=""
    name_policy_full_custom=""

    [ -f "$xkeen_config" ] || return 0
    command -v jq >/dev/null 2>&1 || return 0

    _ks_v=""
    _lpn_raw_a=""
    _lpn_raw_b=""
    _rt_v=""
    _rt_bad=""
    _fr_v=""
    eval "$(printf '%s' "$_xkeen_json_cache" | jq -r '
        def pn(k): (.xkeen[k] | if type == "string" then "s:" + .
                                elif type == "null" then empty
                                else "x:" end) // "";
        def rt: (.xkeen.rci_token) as $t
            | if ($t | type) != "string" then ["", ""]
              elif ($t | explode | all(.[];
                  . == 43 or (. >= 45 and . <= 57) or (. >= 65 and . <= 90) or
                  (. >= 97 and . <= 122) or . == 61 or . == 95 or . == 126
              )) then [$t, ""]
              else ["", "1"] end;
        def fr: .xkeen.fakeip_redirect
            | . == true or (type == "string" and ascii_downcase == "on");
        rt as $r
        | @sh "_ks_v=\(if (.xkeen.killswitch // "off") == "on" then "on" else "off" end)",
          @sh "_lpn_raw_a=\(pn("policy_name"))",
          @sh "_lpn_raw_b=\(pn("policy_full_name"))",
          @sh "_rt_v=\($r[0])",
          @sh "_rt_bad=\($r[1])",
          @sh "_fr_v=\(fr)"' 2>/dev/null)"

    [ "$_ks_v" = "on" ] && killswitch="on"
    [ "$_fr_v" = "true" ] && fakeip_redirect="on"

    rci_token="$_rt_v"
    if [ "$_rt_bad" = "1" ]; then
        log_router "warn" "xkeen.json: rci_token содержит недопустимые символы и проигнорирован"
    fi

    _apply_policy_name_raw policy_name "$_lpn_raw_a"
    name_policy_custom="$_lpn_result"
    _apply_policy_name_raw policy_full_name "$_lpn_raw_b"
    name_policy_full_custom="$_lpn_result"

    # Сравнение без учёта регистра - как при сопоставлении с RCI (ascii_downcase)
    _lpn_a=$(printf '%s' "${name_policy_custom:-$name_policy}" | tr '[:upper:]' '[:lower:]')
    _lpn_b=$(printf '%s' "${name_policy_full_custom:-$name_policy_full}" | tr '[:upper:]' '[:lower:]')
    if [ "$_lpn_a" = "$_lpn_b" ]; then
        name_policy_custom=""
        name_policy_full_custom=""
        _policy_name_warn="${_policy_name_warn}
  Имена политик '${yellow}policy_name${reset}' и '${yellow}policy_full_name${reset}' в xkeen.json совпадают, используются значения по умолчанию"
    fi

    # Пользовательское имя, если задано, заменяет имя по умолчанию
    [ -n "$name_policy_custom" ] && name_policy="$name_policy_custom"
    [ -n "$name_policy_full_custom" ] && name_policy_full="$name_policy_full_custom"
    unset _ks_v _rt_v _rt_bad _fr_v _lpn_raw _lpn_raw_a _lpn_raw_b _lpn_val _lpn_a _lpn_b
}

# stop не использует ни токен RCI, ни killswitch, ни имена политик
# (clean_firewall/proxy_stop работают только с pidof/iptables/ipset),
# поэтому для него это чтение xkeen.json пропускается.
if [ "$1" != "stop" ]; then
    load_json_settings
fi

report_policy_name_warnings() {
    [ -n "$_policy_name_warn" ] || return 0
    log_router "warn" "xkeen.json: некорректные имена встроенных политик, использованы значения по умолчанию"
    log_warning_terminal "$_policy_name_warn"
}

# GOMEMLIMIT для mihomo: доля RAM или абсолютный лимит из xkeen.json.
# Дефолт — 50% RAM (сохраняет прежнее поведение). Внешний
# Здесь окружение приоритетнее автоматического расчёта. Явный core.env применяется перед exec.
load_gomemlimit_settings() {
    gomemlimit_percent=50
    gomemlimit_mb=""

    [ ! -f "$xkeen_config" ] && return 0
    command -v jq >/dev/null 2>&1 || return 0

    _gml_json=$(_xkeen_cached_json)
    _gml_v=$(printf '%s' "$_gml_json" | jq -r '.xkeen.mihomo.gomemlimit_percent // empty' 2>/dev/null)
    if [ -n "$_gml_v" ] && [ "$_gml_v" -ge 1 ] 2>/dev/null && [ "$_gml_v" -le 90 ] 2>/dev/null; then
        gomemlimit_percent="$_gml_v"
    fi
    _gml_v=$(printf '%s' "$_gml_json" | jq -r '.xkeen.mihomo.gomemlimit_mb // empty' 2>/dev/null)
    if [ -n "$_gml_v" ] && [ "$_gml_v" -ge 64 ] 2>/dev/null; then
        gomemlimit_mb="$_gml_v"
    fi
    unset _gml_json _gml_v
}

# Выставляет GOMEMLIMIT и gomemlimit_value (для inject в netfilter-хук).
apply_gomemlimit() {
    [ -n "$GOMEMLIMIT" ] && { gomemlimit_value="$GOMEMLIMIT"; return 0; }

    load_gomemlimit_settings
    gomemlimit_value=""

    if [ -n "$gomemlimit_mb" ]; then
        gomemlimit_value="${gomemlimit_mb}MiB"
        export GOMEMLIMIT="$gomemlimit_value"
        return 0
    fi

    _mem_kb=$(awk '/^MemTotal:/{print $2}' /proc/meminfo 2>/dev/null)
    if [ -n "$_mem_kb" ] && [ "$_mem_kb" -gt 0 ] 2>/dev/null; then
        _goml=$(( _mem_kb * gomemlimit_percent / 100 / 1024 ))
        [ "$_goml" -lt 64 ] && _goml=64
        gomemlimit_value="${_goml}MiB"
        export GOMEMLIMIT="$gomemlimit_value"
    fi
    unset _mem_kb _goml
}

wait_for_webui() {
    max_wait=20
    i=0

    while [ "$i" -lt "$max_wait" ]; do
        pidof nginx >/dev/null 2>&1 && return 0
        sleep 2
        i=$((i + 1))
    done

    return 1
}

wait_for_rci_token() {
    [ -n "$rci_token" ] || return 1

    wait_for_webui || {
        log_router "err" "Веб-интерфейс недоступен"
        return 1
    }

    # nginx-процесс может подняться раньше, чем сам RCI-демон начнёт
    # отвечать на запросы (асинхронная инициализация служб NDM), поэтому
    # даём RCI до ~20 сек на "прогрев" и ретраим именно код 000 / прочие
    # временные коды. 401/403 — это уже реальная проблема токена, здесь
    # ретраить бессмысленно, выходим сразу.
    _rci_wait_attempts=20
    _rci_wait_i=0
    while [ "$_rci_wait_i" -lt "$_rci_wait_attempts" ]; do
        http_code=$(curl --noproxy '*' -ksS -o /dev/null -w "%{http_code}" --connect-timeout 2 -m 5 -H "X-Ndma-Tkn: $rci_token" "${url_server}/${url_policy}") || http_code=""

        case "$http_code" in
            200) return 0 ;;
            401|403)
                log_router "err" "Отсутствует или недействителен токен доступа к RCI роутера"
                log_error_terminal "Отсутствует или недействителен токен доступа к RCI роутера"
                ;;
        esac

        _rci_wait_i=$((_rci_wait_i + 1))
        sleep 1

    done

    log_router "err" "RCI не отвечает (http_code=$http_code)"
    log_error_terminal "RCI не отвечает (http_code=$http_code)"
}
# stop/status не используют curl_api (proxy_stop/proxy_status/clean_firewall
# работают только с pidof/iptables), поэтому недействительный rci_token не
# должен блокировать аварийную остановку и проверку статуса (killswitch-
# инвариант из wiki/Конфигурационный-файл.md). restart/start/cold_start
# зависят от RCI через proxy_start -> api_cache_init -> curl_api, там
# проверка остаётся обязательной.
case "$1" in
    stop|status) : ;;
    start)
        if [ -n "$2" ]; then
            wait_for_rci_token
        fi
        ;;
    *) wait_for_rci_token ;;
esac

# Параметры curl
# Дубль функции: см. heredoc proxy.sh и
# 01_info_common.sh:curl_api — правь все три места синхронно.
curl_api() {
    if [ -n "$rci_token" ]; then
        curl --noproxy '*' --connect-timeout 2 -m 5 -kfsS -H "X-Ndma-Tkn: $rci_token" "$@"
    else
        curl --noproxy '*' --connect-timeout 2 -m 5 -kfsS "$@"
    fi
}

detect_architecture() {
    arm_cpu="false"
    command -v opkg >/dev/null 2>&1 || return
    case "$(opkg print-architecture | awk '!/all/ {print $2; exit}')" in
        aarch64*) arm_cpu="true" ;;
    esac
}

print_policy_info() {
    found="$1"
    has_custom="$2"
    ignored_custom="$3"

    ignore_line=""
    if [ "$ignored_custom" = "yes" ]; then
        ignore_line="
  Пользовательские политики из '${yellow}xkeen.json${reset}' будут проигнорированы"
    fi

    if [ "$extended_msg" != "on" ]; then
        if [ "$found" = "no" ]; then
            log_info_terminal "
  Политика '${yellow}$name_policy${reset}' не найдена в веб-интерфейсе роутера${ignore_line}
  Прокси будет запущен для всех клиентов устройства"
        fi
        return
    fi

    if [ "$found" = "yes" ]; then

        if [ "$has_custom" = "yes" ]; then
            custom_names=$(echo "$user_policies" | cut -d'|' -f1 | tr '\n' ',' | sed 's/,$//; s/,/, /g; s/\\/\\\\/g')
            policies="${name_policy}, ${custom_names}"

            detail_list=""
            if [ -n "$port_donor" ]; then
                detail_list="  - ${yellow}$name_policy${reset} на портах ${green}${port_donor}${reset}"
            elif [ -n "$port_exclude" ]; then
                detail_list="  - ${yellow}$name_policy${reset} на всех портах кроме ${green}${port_exclude}${reset}"
            else
                detail_list="  - ${yellow}$name_policy${reset} на всех портах"
            fi

            custom_details=$(echo "$user_policies" | while IFS='|' read -r p_name p_mark p_mode p_ports; do
                p_name=$(_xkeen_esc "$p_name")
                p_ports=$(_xkeen_esc "$p_ports")
                if [ "$p_mode" = "none" ]; then
                    echo "  - ${yellow}$p_name${reset} только метка (PBR), без перехвата клиентов"
                elif [ "$p_mode" = "include" ]; then
                    echo "  - ${yellow}$p_name${reset} на портах ${green}${p_ports}${reset}"
                elif [ "$p_mode" = "exclude" ]; then
                    echo "  - ${yellow}$p_name${reset} на всех портах кроме ${green}${p_ports}${reset}"
                else
                    echo "  - ${yellow}$p_name${reset} на всех портах"
                fi
            done)

            log_info_terminal "
  Найдены политики '${yellow}${policies}${reset}'
  Прокси будет запущен для клиентов политик:
${detail_list}
${custom_details}"
        else
            if [ -z "$port_donor" ] && [ -z "$port_exclude" ]; then
                log_info_terminal "
  Найдена политика '${yellow}$name_policy${reset}'
  Не определены целевые порты для XKeen
  Прокси будет запущен для клиентов политики '${yellow}$name_policy${reset}' на всех портах"
            elif [ -n "$port_donor" ]; then
                log_info_terminal "
  Найдена политика '${yellow}$name_policy${reset}'
  Определены целевые порты для XKeen
  Прокси будет запущен для клиентов политики '${yellow}$name_policy${reset}'
  на портах ${green}${port_donor}${reset}"
            else
                log_info_terminal "
  Найдена политика '${yellow}$name_policy${reset}'
  Определены порты исключения для XKeen
  Прокси будет запущен для клиентов политики '${yellow}$name_policy${reset}'
  на всех портах кроме ${green}${port_exclude}${reset}"
            fi
        fi
    else
        if [ -n "$port_donor" ]; then
            log_info_terminal "
  Политика '${yellow}$name_policy${reset}' не найдена в веб-интерфейсе роутера${ignore_line}
  Определены целевые порты для XKeen
  Прокси будет запущен для всех клиентов
  на портах ${green}${port_donor}${reset}"
        elif [ -n "$port_exclude" ]; then
            log_info_terminal "
  Политика '${yellow}$name_policy${reset}' не найдена в веб-интерфейсе роутера${ignore_line}
  Определены порты исключения для XKeen
  Прокси будет запущен для всех клиентов
  на всех портах кроме ${green}${port_exclude}${reset}"
        else
            log_info_terminal "
  Политика '${yellow}$name_policy${reset}' не найдена в веб-интерфейсе роутера${ignore_line}
  Не определены целевые порты для XKeen
  Прокси будет запущен для всех клиентов на всех портах"
        fi
    fi
}


# command -v — builtin; case вместо grep: ни which, ни grep не запускаются
_ip_path=$(command -v ip)
case "$(readlink "$_ip_path")" in
    *busybox*)
        log_router "err" "Обнаружена урезанная версия ip (BusyBox). Необходим пакет ip-full"
        log_error_terminal "Обнаружена урезанная версия ip (BusyBox). Необходим пакет: ${yellow}ip-full${reset}"
        ;;
esac

log_clean() { [ "$name_client" = "xray" ] && : > "$log_access" && : > "$log_error"; }

_ac_fetch_json() {
    _af_url="$1"
    _af_tries=0
    while [ "$_af_tries" -lt 3 ]; do
        _af_body=$(curl_api "$_af_url" 2>/dev/null) || _af_body=""
        if [ -n "$_af_body" ] &&
           printf '%s' "$_af_body" | jq -se 'length == 1 and (.[0] | type == "array" or type == "object")' >/dev/null 2>&1; then
            printf '%s' "$_af_body"
            return 0
        fi
        _af_tries=$((_af_tries + 1))
        [ "$_af_tries" -lt 3 ] && usleep 100000 2>/dev/null || :
    done
    return 1
}

api_cache_init() {
    _ac_dir="$xkeen_rundir/.ac.$$"
    mkdir -p "$_ac_dir" 2>/dev/null || {
        [ -n "$api_policy_json" ] || api_policy_json=$(_ac_fetch_json "${url_server}/${url_policy}") || api_policy_json=""
        api_port_json=$(_ac_fetch_json "${url_server}/${url_keenetic_port}") || api_port_json=""
        api_static_json=$(_ac_fetch_json "${url_server}/${url_redirect_port}") || api_static_json=""
        return 0
    }
    _ac_pids=""
    if [ -z "$api_policy_json" ]; then
        ( _ac_fetch_json "${url_server}/${url_policy}" > "$_ac_dir/p" || : > "$_ac_dir/p" ) &
        _ac_pids="$!"
    fi
    ( _ac_fetch_json "${url_server}/${url_keenetic_port}" > "$_ac_dir/k" || : > "$_ac_dir/k" ) &
    _ac_pids="$_ac_pids $!"
    ( _ac_fetch_json "${url_server}/${url_redirect_port}" > "$_ac_dir/s" || : > "$_ac_dir/s" ) &
    _ac_pids="$_ac_pids $!"
    for _ac_p in $_ac_pids; do
        wait "$_ac_p" 2>/dev/null || :
    done
    [ -n "$api_policy_json" ] || api_policy_json=$(cat "$_ac_dir/p" 2>/dev/null)
    api_port_json=$(cat "$_ac_dir/k" 2>/dev/null)
    api_static_json=$(cat "$_ac_dir/s" 2>/dev/null)
    rm -rf "$_ac_dir" 2>/dev/null
}

json_get_ports() { [ -n "$api_port_json" ] && printf '%s' "$api_port_json" | jq -r '(.port // 443)' 2>/dev/null; }

# Получение ssl порта Keenetic
get_keenetic_port() {
    port=$(json_get_ports)
    [ -n "$port" ] && [ "$port" != "443" ] || return 1
    echo "$port"
}

check_ipv6_active() {
    [ -r /proc/net/if_inet6 ] || return 1
    awk '
        $4 == "20" {
            name = $6
            if (name ~ /^ezcfg0$/ || name ~ /^t2s/) next
            found = 1
        }
        END { exit !found }
    ' /proc/net/if_inet6
}

apply_ipv6_state() {
    ipv6_disabled=
    ipv6_disabled=$(sysctl -n net.ipv6.conf.default.disable_ipv6 2>/dev/null || echo "0")

    [ "$ipv6_disabled" -eq 1 ] && return 0

    [ "$ipv6_support" != "off" ] && return 0

    check_ipv6_active || return 0

    sysctl -w net.ipv6.conf.default.disable_ipv6=1 >/dev/null 2>&1

    for dir in /proc/sys/net/ipv6/conf/*; do
        [ -d "$dir" ] || continue
        iface="${dir##*/}"

        case "$iface" in
            all|ezcfg0|t2s*)
                continue
                ;;
            *)
                [ -f "$dir/disable_ipv6" ] && echo "1" > "$dir/disable_ipv6" 2>/dev/null
                ;;
        esac
    done

    ndmc -c 'ipv6 subnet Default' >/dev/null 2>&1
    ndmc -c 'no ipv6 subnet Default' >/dev/null 2>&1
    ndmc -c 'system configuration save' >/dev/null 2>&1

    sleep 2

    if [ "$(sysctl -n net.ipv6.conf.default.disable_ipv6 2>/dev/null)" -eq 1 ]; then
        log_router "notice" "Отключение IPv6 выполнено"
        return 0
    fi
}

get_ipver_support() {
    ip4_supported=$(ip -4 addr show 2>/dev/null | grep -q "inet " && echo true || echo false)
    ip6_supported=$(check_ipv6_active && echo true || echo false)

    iptables_supported=$([ "$ip4_supported" = "true" ] && command -v iptables >/dev/null 2>&1 && echo true || echo false)
    ip6tables_supported=$([ "$ip6_supported" = "true" ] && command -v ip6tables >/dev/null 2>&1 && echo true || echo false)
}

append_multiline() {
    current_value="$1"
    new_value="$2"

    if [ -n "$current_value" ]; then
        printf '%s\n%s' "$current_value" "$new_value"
    else
        printf '%s' "$new_value"
    fi
}

format_routing_mark_items() {
    item_label="$1"
    mark_label="$2"
    raw_items="$3"

    printf '%s\n' "$raw_items" | awk -F '\t' -v item_label="$item_label" -v mark_label="$mark_label" '
        NF == 0 || seen[$0]++ { next }
        {
            status = ($2 == "" ? mark_label " отсутствует" : "найден " mark_label " " $2)
            print "  - " item_label " " $1 ": " status
        }
    '
}

# Функция валидации xkeen.json
validate_xkeen_json() {
    [ ! -f "$xkeen_config" ] && return 0

    _vj_rc=$(_xkeen_cached_json | jq -ser '
      if length != 1 then error("expected one document") else .[0] end |
      if has("xkeen") and .xkeen != null then
        if .xkeen.policy and (.xkeen.policy | (type != "array") or ([.[] | select(has("name") | not)] | length > 0)) then
          "bad_struct"
        else
          "ok"
        end
      else
        "ok"
      end
    ' 2>/dev/null) || {
        log_error_terminal "
  Валидация JSON: файл '${yellow}xkeen.json${reset}' содержит синтаксические ошибки
  Запуск прокси невозможен
"
    }

    if [ "$_vj_rc" = "bad_struct" ]; then
        log_error_terminal "
  Файл '${yellow}xkeen.json${reset}' имеет неверную структуру
  Запуск прокси невозможен
"
    fi

    return 0
}

# Функция поиска резервных копий конфигурационных файлов Xray
check_xray_backups() {
    [ "$name_client" != "xray" ] && return 0

    # Ищем json-файлы с типичными признаками копий
    bad_files=$(find "$directory_xray_config" -maxdepth 1 -type f \( -iname "*bak*.json" -o -iname "*old*.json" -o -iname "*copy*.json" -o -iname "*копия*.json" -o -iname "*orig*.json" -o -iname "*save*.json" -o -iname "*temp*.json" -o -iname "*tmp*.json" -o -name "*(*).json" \))

    if [ -n "$bad_files" ]; then
        bad_list=$(printf '%s\n' "$bad_files" | awk -F/ '{print "  - " $NF}')
        
        log_error_terminal "
  В директории конфигурации Xray найдены резервные копии:
${light_blue}${bad_list}${reset}

  Измените расширение резервных копий, например, на ${yellow}.bak${reset}
  Либо переместите их в поддиректорию
  Запуск ${yellow}XKeen${reset} ${red}отменен${reset}
"
    fi
    return 0
}

build_allowed_policy_marks() {
    include_service_mark="$1"
    allowed_marks=""
    policy_hex_marks="$policy_mark $policy_mark_full"

    if [ "$include_service_mark" = "yes" ]; then
        allowed_marks="255"
    fi

    if [ -n "$user_policies" ]; then
        user_policy_hex_marks=$(printf '%s\n' "$user_policies" | awk -F'|' '$2 != "" {print "0x"$2}')
        policy_hex_marks="$policy_hex_marks $user_policy_hex_marks"
    fi

    for policy_hex_mark in $policy_hex_marks; do
        policy_mark_dec=$(hex_mark_to_decimal "$policy_hex_mark" 2>/dev/null)
        [ -n "$policy_mark_dec" ] && allowed_marks="$allowed_marks $policy_mark_dec"
    done

    if [ -n "$allowed_marks" ]; then
        allowed_marks=$(printf '%s\n' $allowed_marks | awk '!seen[$0]++' | tr '\n' ' ' | sed 's/ $//')
    fi

    printf '%s\n' "$allowed_marks"
}

format_allowed_marks_display() {
    printf '%s\n' "$1" | awk '{ for (i = 1; i <= NF; i++) if (!seen[$i]++) out = (out == "") ? $i : out ", " $i } END { print out }'
}

format_single_line_error() {
    printf '%s' "$1" | tr '\n' ' ' | sed 's/[[:space:]]\{1,\}/ /g; s/^ //; s/ $//'
}

convert_mihomo_yaml_to_json() {
    config_file="$1"
    tmp_base="${TMPDIR:-/tmp}/xkeen_mihomo_json.$$"
    out_file="${tmp_base}.out"
    err_file="${tmp_base}.err"

    rm -f "$out_file" "$err_file"

    if yq -o=json '.' "$config_file" >"$out_file" 2>"$err_file" \
        && jq -e . <"$out_file" >/dev/null 2>&1; then
        cat "$out_file"
        rm -f "$out_file" "$err_file"
        return 0
    fi

    last_stderr=$(format_single_line_error "$(cat "$err_file" 2>/dev/null)")
    rm -f "$out_file" "$err_file"

    if [ -n "$last_stderr" ]; then
        printf '%s' "не удалось преобразовать YAML в JSON через yq: $last_stderr"
    else
        printf '%s' "yq не вернул валидный JSON"
    fi

    return 1
}

validate_client_routing_mark() {
    validation_mode="$1"
    include_service_mark="$2"

    bad_items=""
    has_items="false"
    allowed_marks=$(build_allowed_policy_marks "$include_service_mark")
    validation_errors=""
    mark_msg=""
    item_label=""
    item_label_plural=""
    config_hint=""
    needs_attention="false"
    allowed_marks_display=""
    global_mark_valid="false"
    provider_mark_valid="false"

    allowed_marks_display=$(format_allowed_marks_display "$allowed_marks")
    if [ "$name_client" = "xray" ]; then
        mark_msg="mark"
        item_label="outbound"
        item_label_plural="outbounds"
        config_hint="  Для Xray задайте ${green}mark${reset} в ${yellow}streamSettings.sockopt${reset} у всех реальных outbounds, кроме служебных (${yellow}blackhole${reset}, ${yellow}loopback${reset})"

        for file in "$directory_xray_config"/*.json; do
            [ -f "$file" ] || continue

            outbounds_state=$(strip_json_comments "$file" | jq -r '
                if .outbounds == null then
                    "missing"
                elif (.outbounds | type) == "array" then
                    "array"
                else
                    "invalid"
                end
            ' 2>&1)
            outbounds_state_rc=$?

            if [ "$outbounds_state_rc" -ne 0 ]; then
                validation_errors=$(append_multiline "$validation_errors" "$(basename "$file"): $outbounds_state")
                continue
            fi

            case "$outbounds_state" in
                missing)
                    continue
                    ;;
                invalid)
                    validation_errors=$(append_multiline "$validation_errors" "$(basename "$file"): поле .outbounds должно быть массивом")
                    continue
                    ;;
                array)
                    has_items="true"
                    ;;
            esac

            current_bad=$(strip_json_comments "$file" | jq -r --arg allowed "$allowed_marks" '
                def flatten_nested_arrays:
                    if type == "array" then
                        .[] | flatten_nested_arrays
                    else
                        .
                    end;

                (.outbounds // [])
                | .[]?
                | flatten_nested_arrays
                | select(type == "object")
                | select((.protocol // "") != "blackhole" and (.protocol // "") != "loopback")
                | select(((.protocol // "") == "dns" and ((.settings? | if type == "object" then . else {} end | .address? // "") == "")) | not)
                | (.streamSettings? | if type == "object" then . else {} end) as $stream
                | ($stream.sockopt? | if type == "object" then . else {} end) as $sockopt
                | select(($sockopt.dialerProxy? // "") == "")
                | ($sockopt.mark? // null) as $mark
                | select(($allowed | split(" ") | index((if $mark == null or $mark == "" then "" else ($mark | tostring) end))) | not)
                | [(.tag // .protocol // "<unnamed>"), (if $mark == null or $mark == "" then "" else ($mark | tostring) end)] | @tsv
            ' 2>&1)
            current_bad_rc=$?

            if [ "$current_bad_rc" -ne 0 ]; then
                validation_errors=$(append_multiline "$validation_errors" "$(basename "$file"): $current_bad")
                continue
            fi

            if [ -n "$current_bad" ]; then
                bad_items=$(append_multiline "$bad_items" "$current_bad")
            fi
        done

    elif [ "$name_client" = "mihomo" ]; then
        mark_msg="routing-mark"
        item_label="proxy"
        item_label_plural="proxies"
        config_hint="  Для Mihomo задайте ${green}routing-mark${reset} глобально либо у нужных ${yellow}proxies${reset}/${yellow}proxy-providers${reset}"

        if [ -f "$mihomo_config" ]; then
            mihomo_json=$(convert_mihomo_yaml_to_json "$mihomo_config")
            mihomo_json_rc=$?

            if [ "$mihomo_json_rc" -ne 0 ]; then
                validation_errors=$(append_multiline "$validation_errors" "$(basename "$mihomo_config"): $mihomo_json")
            else
                if ! _vm_out=$(printf '%s' "$mihomo_json" | jq -ser --arg allowed "$allowed_marks" '
                    if length != 1 then error("expected one document") else .[0] end |
                    def values_or_items:
                        if type == "object" or type == "array" then .[]? else empty end;
                    def flatten_nested_arrays:
                        if type == "array" then .[] | flatten_nested_arrays else . end;
                    if type != "object" then
                        "NOT_OBJECT"
                    else
                        ($allowed | split(" ")) as $allow_list |
                        ((.["routing-mark"]? // null) as $gm | if $gm != null and (($allow_list | index($gm | tostring)) != null) then true else false end) as $gvalid |
                        ([(.["proxy-providers"] // empty) | values_or_items | select(type == "object") | (.override? | if type == "object" then . else {} end) | .["routing-mark"]? as $pm | select($pm != null) | (($allow_list | index($pm | tostring)) != null)] | any) as $pvalid |
                        if .proxies == null then
                            "MISSING\t\($gvalid)\t\($pvalid)"
                        elif (.proxies | type) != "array" then
                            "INVALID\t\($gvalid)\t\($pvalid)"
                        else
                            "ARRAY\t\($gvalid)\t\($pvalid)",
                            ((.proxies // []) | .[]? | flatten_nested_arrays | select(type == "object") | (.["routing-mark"]? // null) as $m |
                             select(if $m == null or $m == "" then ($gvalid | not) else (($allow_list | index($m | tostring)) == null) end) |
                             "BAD\t" + ([.name // .type // "<unnamed>", (if $m == null or $m == "" then "" else ($m | tostring) end)] | @tsv))
                        end
                    end
                ' 2>&1); then
                    validation_errors=$(append_multiline "$validation_errors" "$(basename "$mihomo_config"): $_vm_out")
                else
                    _vm_hdr=$(printf '%s\n' "$_vm_out" | sed -n '1p')
                    case "$_vm_hdr" in
                        NOT_OBJECT)
                            validation_errors=$(append_multiline "$validation_errors" "$(basename "$mihomo_config"): корень config.yaml должен быть map/object")
                            ;;
                        MISSING*)
                            IFS='	' read -r _vm_st global_mark_valid provider_mark_valid <<EOF
$_vm_hdr
EOF
                            if [ "$global_mark_valid" != "true" ] && [ "$provider_mark_valid" != "true" ]; then
                                validation_errors=$(append_multiline "$validation_errors" "$(basename "$mihomo_config"): не найдены proxies и нет глобального/provider routing-mark для проверки")
                            fi
                            ;;
                        INVALID*)
                            validation_errors=$(append_multiline "$validation_errors" "$(basename "$mihomo_config"): поле .proxies должно быть массивом")
                            ;;
                        ARRAY*)
                            has_items="true"
                            current_bad=$(printf '%s\n' "$_vm_out" | sed -n 's/^BAD	//p')
                            if [ -n "$current_bad" ]; then
                                bad_items=$(append_multiline "$bad_items" "$current_bad")
                            fi
                            ;;
                    esac
                fi
            fi
        else
            validation_errors=$(append_multiline "$validation_errors" "config.yaml: файл не найден")
        fi
    fi

    if [ -n "$validation_errors" ] || [ -n "$bad_items" ] || { [ "$name_client" = "xray" ] && [ "$has_items" != "true" ]; }; then
        needs_attention="true"
    fi

    [ "$needs_attention" != "true" ] && return 0

    error_details=""

    if [ "$name_client" = "xray" ] && [ "$has_items" != "true" ] && [ -z "$validation_errors" ]; then
        validation_errors=$(append_multiline "$validation_errors" "Не найдены реальные outbounds для проверки")
    fi

    if [ -n "$validation_errors" ]; then
        validation_list=$(_xkeen_esc "$(printf '%s\n' "$validation_errors" | awk '!seen[$0]++ {print "  - " $0}')")
        error_details="${error_details}

  Не удалось полностью проверить конфигурацию:
${light_blue}${validation_list}${reset}"
    fi

    if [ -n "$bad_items" ]; then
        bad_list=$(_xkeen_esc "$(format_routing_mark_items "$item_label" "$mark_msg" "$bad_items")")
        error_details="${error_details}

  Проблемные ${item_label_plural}:
${light_blue}${bad_list}${reset}"
    fi

    if [ -n "$bad_items" ] || { [ "$name_client" = "xray" ] && [ "$has_items" != "true" ] && [ -z "$validation_errors" ]; }; then
        validation_summary="не найден"
        pbr_validation_summary="не найден корректный"
    else
        validation_summary="не удалось проверить"
        pbr_validation_summary="не удалось проверить корректный"
    fi

    if [ "$validation_mode" = "pbr" ]; then
        log_error_terminal "
  Включена strict PBR-проверка, но у исходящих подключений ${yellow}${core_title}${reset} ${pbr_validation_summary} ${yellow}mark/routing-mark${reset} политики Keenetic$error_details

  Разрешённые policy marks Keenetic: ${yellow}${allowed_marks_display}${reset}
$config_hint
  Служебная метка ${yellow}255${reset} не является policy mark и не подходит для PBR
  Получите код политики командой ${yellow}xkeen -pbr codes${reset} и укажите его в конфигурации
  Управление режимом: ${yellow}xkeen -pbr on${reset} | ${yellow}xkeen -pbr off${reset} | ${yellow}xkeen -pbr status${reset}
"
    else
        log_warning_terminal "
  Для проксирования трафика Entware требуется его маркировка
  В конфигурации ${yellow}${core_title}${reset} ${validation_summary} ${yellow}mark/routing-mark${reset} для bypass$error_details

  Для обычного Entware proxy можно использовать служебную метку ${yellow}255${reset}
  Разрешённые bypass marks: ${yellow}${allowed_marks_display}${reset}
$config_hint
  Если нужно направить сам ${yellow}${core_title}${reset} через конкретную политику Keenetic, используйте код из ${yellow}xkeen -pbr codes${reset}

  Отсутствие маркировки в этом режиме приведет к петле трафика и зависанию роутера
  Проксирование трафика Entware ${red}отключено${reset} для безопасности"
        proxy_router="off"
    fi

    return 0
}

validate_entware_proxy_mark() {
    [ "$proxy_router" != "on" ] && return 0
    validate_client_routing_mark "entware" "yes"
}

validate_pbr_routing_mark() {
    [ "$pbr_strict" != "on" ] && return 0

    allowed_policy_marks=$(build_allowed_policy_marks "no")
    if [ -z "$allowed_policy_marks" ]; then
        log_error_terminal "
  Не удалось получить коды политик Keenetic для PBR
  Создайте или проверьте политику в веб-интерфейсе Keenetic и повторите ${yellow}xkeen -pbr codes${reset}
  Служебная метка ${yellow}255${reset} не является policy mark и не подходит для PBR
"
    fi

    validate_client_routing_mark "pbr" "no"
}

load_user_ipset_family() {
    set_name="$1"
    family="$2"
    addr_regex="$3"
    source_file="$4"
    tmp="${set_name}_tmp"

    # Основной набор создаём вне `ipset restore`: на ipset v7.24 строка
    # `create <set> hash:net family <fam> -exist` внутри restore падает на
    # строке 1, если существующий набор был создан с доп. флагами (comment,
    # counters, timeout), хотя `swap` между hash:net наборами работает.
    # swap стоит последним: при ошибке на любом add restore прерывается до него.
    ipset list -n "$set_name" >/dev/null 2>&1 || ipset create "$set_name" hash:net family "$family" -exist 2>/dev/null || :
    # Не отправляем swap после ошибки чтения (совместимо с POSIX sh / dash / старым BusyBox ash без pipefail).
    _cleaned=$(sed -e 's/\r$//' -e 's/#.*//' -e '/^[[:space:]]*$/d' "$source_file") || {
        ipset destroy "$tmp" 2>/dev/null
        return 1
    }
    _adds=""
    if [ -n "$_cleaned" ]; then
        _matches=$(printf '%s\n' "$_cleaned" | grep -Eo "$addr_regex")
        _grep_rc=$?
        case "$_grep_rc" in
            0)
                _adds=$(printf '%s\n' "$_matches" | awk -v s="$tmp" '{print "add "s" "$1}') || {
                    ipset destroy "$tmp" 2>/dev/null
                    return 1
                }
                ;;
            1) ;;
            *)
                ipset destroy "$tmp" 2>/dev/null
                return 1
                ;;
        esac
    fi
    if {
        printf 'create %s hash:net family %s -exist\n' "$tmp" "$family"
        printf 'flush %s\n' "$tmp"
        [ -n "$_adds" ] && printf '%s\n' "$_adds"
        printf 'swap %s %s\ndestroy %s\n' "$set_name" "$tmp" "$tmp"
    } | ipset restore -exist; then
        :
    else
        # restore прервался: убираем недозаполненный tmp (основной набор цел)
        ipset destroy "$tmp" 2>/dev/null
        return 1
    fi
}

# Функция загрузки пользовательских исключений в ipset
load_user_ipset() {
    if [ -s "$file_ip_exclude" ]; then
        [ "$iptables_supported" = "true" ] && load_user_ipset_family user_exclude inet '([0-9]{1,3}\.){3}[0-9]{1,3}(/[0-9]{1,2})?' "$file_ip_exclude"
        [ "$ip6tables_supported" = "true" ] && load_user_ipset_family user_exclude6 inet6 '([0-9a-fA-F]{0,4}:){1,7}[0-9a-fA-F]{0,4}(/[0-9]{1,3})?' "$file_ip_exclude"
    elif [ -f "$file_ip_exclude" ]; then
        [ "$iptables_supported" = "true" ] && { ipset list -n user_exclude >/dev/null 2>&1 || ipset create user_exclude hash:net family inet -exist; } && ipset flush user_exclude 2>/dev/null
        [ "$ip6tables_supported" = "true" ] && { ipset list -n user_exclude6 >/dev/null 2>&1 || ipset create user_exclude6 hash:net family inet6 -exist; } && ipset flush user_exclude6 2>/dev/null
    fi

    # Обработка списка исключений из geo_exclude
    if [ -s "$ru_override" ]; then
        [ "$iptables_supported" = "true" ] && load_user_ipset_family geo_override inet '([0-9]{1,3}\.){3}[0-9]{1,3}(/[0-9]{1,2})?' "$ru_override"
        [ "$ip6tables_supported" = "true" ] && load_user_ipset_family geo_override6 inet6 '([0-9a-fA-F]{0,4}:){1,7}[0-9a-fA-F]{0,4}(/[0-9]{1,3})?' "$ru_override"
    else
        # Если файла исключений нет или он пуст, гарантируем пустые сеты
        [ "$iptables_supported" = "true" ] && { ipset list -n geo_override >/dev/null 2>&1 || ipset create geo_override hash:net family inet -exist; } && ipset flush geo_override 2>/dev/null
        [ "$ip6tables_supported" = "true" ] && { ipset list -n geo_override6 >/dev/null 2>&1 || ipset create geo_override6 hash:net family inet6 -exist; } && ipset flush geo_override6 2>/dev/null
    fi
}

# Функция чтения пользовательских портов из файлов
read_ports_from_file() {
    file_ports="$1"
    [ -f "$file_ports" ] || return

    sed -e 's/\r$//' -e 's/#.*//' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e '/^$/d' "$file_ports"
}

# Функция обработки, валидации и нормализации списка портов
validate_and_clean_ports() {
    input_ports="$1"
    mandatory_ports="$2"
    [ -z "$input_ports" ] && [ -z "$mandatory_ports" ] && return 1

    echo "${mandatory_ports}${mandatory_ports:+,}${input_ports}" | tr ',' '\n' | awk '
        function is_valid(p) {
            return p ~ /^[0-9]+$/ && p > 0 && p <= 65535
        }
        {
            gsub(/[[:space:]]/, "", $0)
            gsub(/-/, ":", $0)
            if ($0 == "") next

            n = split($0, a, ":")

            if (n == 1) {
                if (is_valid(a[1])) {
                    print a[1]
                }
            }

            else if (n == 2) {
                if (is_valid(a[1]) && is_valid(a[2])) {
                    start = a[1]
                    end   = a[2]

                    if (start > end) {
                        tmp = start
                        start = end
                        end = tmp
                    }

                    if (start <= end) {
                        print start ":" end
                    }
                }
            }
        }
    ' | sort -n -u | tr '\n' ',' | sed 's/,$//'
}

# Функция обработки пользовательских портов
process_user_ports() {
    raw_donor=$(read_ports_from_file "$file_port_proxying")
    [ -n "$raw_donor" ] && port_donor=$(validate_and_clean_ports "$raw_donor" "80,443") || port_donor=""
    port_exclude=$(validate_and_clean_ports "$(read_ports_from_file "$file_port_exclude")")

    if [ -n "$port_donor" ] && [ -n "$port_exclude" ]; then
        log_warning_terminal "
  Заданы и порты проксирования, и порты исключения
  Прокси будет запущен на портах проксирования, порты исключения игнорируются"
        port_exclude=""
    fi
}

# Функция нормализации сторонних политик
process_mark_var() {
    local var_name="$1"
    local current_marks
    local clean_mark=""
    local val
    local mask
    local mark
    local IFS=', '

    eval "current_marks=\"\$$var_name\""
    [ -n "$current_marks" ] || return

    for mark in $current_marks; do
        [ -n "$mark" ] || continue

        case "$mark" in
            */*) val=${mark%%/*}; mask=${mark#*/} ;;
            *)   val="$mark";     mask="" ;;
        esac

        val=${val#0x}
        val=${val#0X}
        mask=${mask#0x}
        mask=${mask#0X}

        case "$val" in
            ''|*[!0-9a-fA-F]*) continue ;;
        esac

        case "$mask" in
            '')             clean_mark="$clean_mark 0x$val" ;;
            *[!0-9a-fA-F]*) continue ;;
            *)              clean_mark="$clean_mark 0x$val/0x$mask" ;;
        esac
    done

    clean_mark=${clean_mark# }
    [ -n "$clean_mark" ] || log_router "warn" "Значение $var_name отброшено при нормализации, правила для этой метки не создаются"
    eval "$var_name=\"\$clean_mark\""
}


# Поиск конфигураций DNS
check_dns_config() {
    [ "$proxy_dns" != "on" ] && echo "false" && return

    if [ "$name_client" = "xray" ]; then
        for file in "$directory_xray_config"/*.json; do
            [ -f "$file" ] || continue
            strip_json_comments "$file" | jq -e '.dns.servers? != null' >/dev/null 2>&1 && { echo "true"; return; }
        done
    elif [ "$name_client" = "mihomo" ]; then
        [ -f "$mihomo_config" ] && yq -e '.dns.enable == true' "$mihomo_config" >/dev/null 2>&1 && { echo "true"; return; }
    fi

    echo "false"
}
[ "$1" = "stop" ] || file_dns=$(check_dns_config)

_is_valid_dns_port() {
    case "$1" in
        ''|*[!0-9]*|0*) return 1 ;;
    esac
    [ "${#1}" -le 5 ] && [ "$1" -le 65535 ]
}

_sanitize_dns_port() {
    eval "_dp_val=\$$1"
    if ! _is_valid_dns_port "$_dp_val"; then
        log_router "warn" "$1='$_dp_val' некорректен (ожидается 1-65535), используется 53"
        eval "$1=53"
    fi
    unset _dp_val
}

sanitize_dns_ports() {
    if [ "$file_dns" = "true" ] && [ "$proxy_dns" = "on" ]; then
        _sanitize_dns_port port_dns
    fi
    if [ "$aghfix" = "on" ]; then
        _sanitize_dns_port aghport
    fi
}
[ "$1" = "stop" ] || sanitize_dns_ports

# Кэш зарегистрированных в ядре модулей
_registered_modules=""
_load_registered_modules_cache() {
    for _f in /proc/net/ip_tables_matches /proc/net/ip_tables_targets; do
        [ -f "$_f" ] || continue
        while IFS= read -r _n; do
            [ -n "$_n" ] && _registered_modules="$_registered_modules xt_$_n"
        done < "$_f"
    done

    _registered_modules=" $_registered_modules "
}
_load_registered_modules_cache

# Кэш списка загруженных модулей; is_module_loaded читает его без форков
_loaded_modules=""
_refresh_modules_cache() { _loaded_modules=" $(lsmod 2>/dev/null | awk '{print $1}' | tr '\n' ' ')$_registered_modules"; }

is_module_loaded() {
    case "$_loaded_modules" in
        *" $1 "*) return 0 ;;
        *) return 1 ;;
    esac
}

# Определение пути к модулям
find_module_path() {
    module_name="$1"

    for dir in "$directory_os_modules" "$directory_user_modules" "$directory_opkg_modules" "$directory_system_modules"; do
        if [ -f "$dir/$module_name" ]; then
            echo "$dir/$module_name"
            return 0
        fi
    done
    return 1
}

# Загрузка модулей
load_modules() {
    name="${1%.ko}"

    if ! is_module_loaded "$name"; then
        module_path=$(find_module_path "$1")
        if [ -n "$module_path" ]; then
            insmod "$module_path" >/dev/null 2>&1
        fi
    fi
}

# Проверка xt_TPROXY/xt_socket. Вызывается ПОСЛЕ configure_dscp_force_proxy:
# только тогда известен режим xkeen_full (mode_proxy_full). Сами модули
# загружает get_modules (load_modules), здесь только проверка.
check_tproxy_modules() {
    _tp_users=""
    case "$mode_proxy" in
        TProxy|Hybrid) _tp_users="xkeen (${mode_proxy})" ;;
    esac
    case "$mode_proxy_full" in
        TProxy|Hybrid) _tp_users="${_tp_users:+$_tp_users, }xkeen_full (${mode_proxy_full})" ;;
    esac
    [ -n "$_tp_users" ] || return 0

    _refresh_modules_cache
    for module in xt_TPROXY.ko xt_socket.ko; do
        if ! is_module_loaded "${module%.ko}"; then
            proxy_stop
            log_router "err" "Модуль ${module} не загружен"
            log_error_terminal "
  Модуль '${light_blue}${module}${reset}' не загружен
  Невозможно запустить XKeen в режиме TProxy без него: ${_tp_users}
  Установите компонент роутера '${yellow}Модули ядра подсистемы Netfilter${reset}'
"
        fi
    done
}

# Обработка модулей и портов
get_modules() {
    _refresh_modules_cache
    _gm_dirty=0
    for _gm_mod in xt_comment.ko xt_TPROXY.ko xt_socket.ko xt_multiport.ko xt_dscp.ko; do
        if ! is_module_loaded "${_gm_mod%.ko}"; then
            load_modules "$_gm_mod"
            _gm_dirty=1
        fi
    done
    [ "$_gm_dirty" -eq 1 ] && _refresh_modules_cache

    if ! is_module_loaded xt_comment; then
        log_router "err" "Модуль xt_comment не загружен"
        log_error_terminal "
  Модуль '${light_blue}xt_comment${reset}' не загружен
  Невозможно запустить XKeen без него
  Установите компонент роутера '${yellow}Модули ядра подсистемы Netfilter${reset}'
"
    fi

    _modules_prepared=1

    if [ -n "$port_donor" ] || [ -n "$port_exclude" ]; then
        if ! is_module_loaded xt_multiport; then
            log_router "warn" "Модуль xt_multiport не загружен"
            log_warning_terminal "
  Модуль '${light_blue}xt_multiport${reset}' не загружен
  Невозможно использовать выбранные порты без него
  Установите компонент роутера '${yellow}Модули ядра подсистемы Netfilter${reset}'

  Прокси будет запущен на всех портах"
            port_donor=""
            port_exclude=""
        fi
    fi

    if [ -n "$dscp_force_proxy" ] || [ -n "$dscp_exclude" ] || [ -n "$dscp_proxy" ]; then
        if ! is_module_loaded xt_dscp; then
            log_router "warn" "Модуль xt_dscp не загружен"
            log_warning_terminal "
  Модуль '${light_blue}xt_dscp${reset}' не загружен
  Работа с DSCP-метками невозможна
  Установите компонент роутера '${yellow}Модули ядра подсистемы Netfilter${reset}'"
            dscp_force_proxy=""
            dscp_exclude=""
            dscp_proxy=""
        fi
    fi
}

# Получение transparent inbound'ов Xray
_invalidate_inbounds_cache() { rm -f "$xkeen_rundir/inbounds-cache"; }

get_xray_transparent_inbounds() {
    cache_file="$xkeen_rundir/inbounds-cache"
    cache_valid=0
    if [ -f "$cache_file" ]; then
        # Встроенный test -nt вместо find|head: ни одного форка на проверку
        # (функция вызывается ~12 раз за старт). Семантика та же: mtime строго новее.
        cache_valid=1
        for newer in "$directory_xray_config"/*.json; do
            if [ "$newer" -nt "$cache_file" ]; then
                cache_valid=0
                break
            fi
        done
    fi
    if [ "$cache_valid" = "1" ]; then
        cat "$cache_file"
        return 0
    fi
    cache_tmp="${cache_file}.tmp.$$"
    {
        for file in "$directory_xray_config"/*.json; do
            [ -f "$file" ] || continue

            strip_json_comments "$file" |
            jq -r --arg file "$file" '
                .inbounds[]? |
                select(
                    (.protocol == "dokodemo-door" or .protocol == "tunnel") and
                    ((.settings.followRedirect? // false) == true)
                ) |
                (.streamSettings.sockopt.tproxy? // "") as $tproxy |
                select($tproxy == "" or $tproxy == "redirect" or $tproxy == "tproxy") |
                [
                    (if $tproxy == "tproxy" then "tproxy" else "redirect" end),
                    (.port // ""),
                    (.settings.allowedNetwork // .settings.network // ""),
                    (.tag // ""),
                    $file
                ] | @tsv
            ' 2>/dev/null
        done
    } > "$cache_tmp"
    mv "$cache_tmp" "$cache_file"
    cat "$cache_file"
}

get_xray_port_by_mode() {
    mode="$1"
    # Отдельный DSCP force-inbound не должен подменять штатный transparent inbound.
    ignore_tag="$dscp_force_proxy_tag"
    ignore_tag_redirect="${dscp_force_proxy_tag}-redirect"
    ignore_tag_tproxy="${dscp_force_proxy_tag}-tproxy"
    port=$(
        get_xray_transparent_inbounds |
        awk -F '\t' -v mode="$mode" -v ignore_tag="$ignore_tag" -v ignore_tag_redirect="$ignore_tag_redirect" -v ignore_tag_tproxy="$ignore_tag_tproxy" '
            $1 == mode && $4 != ignore_tag && $4 != ignore_tag_redirect && $4 != ignore_tag_tproxy && $2 != "" {
                print $2
                exit
            }
        '
    )

    echo "$port"
}

get_xray_network_by_mode() {
    mode="$1"
    ignore_tag="$dscp_force_proxy_tag"
    ignore_tag_redirect="${dscp_force_proxy_tag}-redirect"
    ignore_tag_tproxy="${dscp_force_proxy_tag}-tproxy"
    network=$(
        get_xray_transparent_inbounds |
        awk -F '\t' -v mode="$mode" -v ignore_tag="$ignore_tag" -v ignore_tag_redirect="$ignore_tag_redirect" -v ignore_tag_tproxy="$ignore_tag_tproxy" '
            function add_networks(value, count, i, item) {
                gsub(/,/, " ", value)
                gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
                if (value == "") {
                    return
                }

                count = split(value, items, /[[:space:]]+/)
                for (i = 1; i <= count; i++) {
                    item = items[i]
                    if (item != "" && !seen[item]++) {
                        order[++order_count] = item
                    }
                }
            }

            $1 == mode && $4 != ignore_tag && $4 != ignore_tag_redirect && $4 != ignore_tag_tproxy {
                add_networks($3)
            }

            END {
                for (i = 1; i <= order_count; i++) {
                    printf "%s%s", order[i], (i < order_count ? " " : "")
                }
            }
        '
    )

    echo "$network"
}

get_xray_port_by_tag_mode() {
    tag="$1"
    mode="$2"
    port=$(
        get_xray_transparent_inbounds |
        awk -F '\t' -v tag="$tag" -v mode="$mode" '
            $4 == tag && $1 == mode && $2 != "" {
                print $2
                exit
            }
        '
    )

    echo "$port"
}

get_xray_network_by_tag_mode() {
    tag="$1"
    mode="$2"
    network=$(
        get_xray_transparent_inbounds |
        awk -F '\t' -v tag="$tag" -v mode="$mode" '
            function add_networks(value, count, i, item) {
                gsub(/,/, " ", value)
                gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
                if (value == "") {
                    return
                }

                count = split(value, items, /[[:space:]]+/)
                for (i = 1; i <= count; i++) {
                    item = items[i]
                    if (item != "" && !seen[item]++) {
                        order[++order_count] = item
                    }
                }
            }

            $4 == tag && $1 == mode {
                add_networks($3)
            }

            END {
                for (i = 1; i <= order_count; i++) {
                    printf "%s%s", order[i], (i < order_count ? " " : "")
                }
            }
        '
    )

    echo "$network"
}

# Кэш разбора config.yaml Mihomo (listeners+rules) с mtime-инвалидацией
# по единственному файлу конфига — тот же паттерн, что у get_xray_transparent_inbounds,
# но без проекции: горячему пути resolve_dscp_force_proxy() нужны разные поля
# разных listener'ов, поэтому кэшируется весь JSON, а выборки идут через jq.
_invalidate_mihomo_config_cache() { rm -f "$xkeen_rundir/mihomo-config-cache"; }

get_mihomo_config_cache() {
    cache_file="$xkeen_rundir/mihomo-config-cache"
    cache_valid=0
    if [ -f "$cache_file" ]; then
        [ "$mihomo_config" -nt "$cache_file" ] || cache_valid=1
    fi
    if [ "$cache_valid" = "1" ]; then
        cat "$cache_file"
        return 0
    fi
    cache_tmp="${cache_file}.tmp.$$"
    if ! yq -o=json 'explode(.)' "$mihomo_config" >"$cache_tmp" 2>/dev/null || [ ! -s "$cache_tmp" ]; then
        rm -f "$cache_tmp"
        return 1
    fi
    if ! mv -f "$cache_tmp" "$cache_file"; then
        rm -f "$cache_tmp"
        return 1
    fi
    cat "$cache_file"
}

get_mihomo_listener_field_by_name() {
    listener_name="$1"
    field_name="$2"

    get_mihomo_config_cache >/dev/null || return 1
    jq -r --arg name "$listener_name" --arg field "$field_name" '
        .listeners[]? | select(.name == $name) | .[$field] // ""
    ' "$xkeen_rundir/mihomo-config-cache" 2>/dev/null | sed -n '1p'
}

get_mihomo_listener_rule_proxy_by_name() {
    listener_name="$1"

    get_mihomo_config_cache >/dev/null || return 1
    jq -r '.rules[]? // empty' "$xkeen_rundir/mihomo-config-cache" 2>/dev/null | awk -F',' -v tag="$listener_name" '
        {
            gsub(/^[[:space:]]+|[[:space:]]+$/, "", $1)
            gsub(/^[[:space:]]+|[[:space:]]+$/, "", $2)
            gsub(/^[[:space:]]+|[[:space:]]+$/, "", $3)
        }
        $1 == "IN-NAME" && $2 == tag { print $3; exit }
    '
}

# listener_type вторым аргументом — если вызывающий код (find_dscp_force_listener)
# уже получил type тем же get_mihomo_listener_field_by_name, повторный запрос не нужен.
get_mihomo_listener_network_by_name() {
    listener_name="$1"
    if [ "$#" -ge 2 ]; then
        listener_type="$2"
    else
        listener_type=$(get_mihomo_listener_field_by_name "$listener_name" "type")
    fi

    case "$listener_type" in
        redir)
            echo "tcp"
            ;;
        tproxy)
            udp_enabled=$(get_mihomo_listener_field_by_name "$listener_name" "udp") || return 1
            if [ "$udp_enabled" = "true" ]; then
                echo "tcp udp"
            else
                echo "tcp"
            fi
            ;;
        *)
            echo ""
            ;;
    esac
}

# Получение порта для Redirect
_mihomo_plain_key() {
    awk -v key="$1" '
        /^[[:space:]]*#/ || /^[[:space:]]*$/ { next }
        /^---/ || /^\.\.\./ { unsafe=1 }
        /^[^[:space:]]/ && !/^[A-Za-z0-9_-]+:([[:space:]]|$)/ { unsafe=1 }
        !data && /^[[:space:]]/ { unsafe=1 }
        { data=1 }
        index($0,key ":")==1 {
            if (++seen > 1) unsafe=1
            value=substr($0,length(key)+2)
            sub(/[[:space:]]+#.*/, "", value)
            gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
            if (value ~ /[&*{}]/ || value ~ /^["\047]/) unsafe=1
        }
        END {
            if (unsafe) exit 1
            if (key=="listeners") { if (!seen && data) print "absent"; exit }
            if (value ~ /^(0|[1-9][0-9]*)$/) print value
        }
    ' "$mihomo_config"
}

get_port_redirect() {
    if [ "$name_client" = "xray" ]; then
        port=$(get_xray_port_by_mode "redirect")
        [ -n "$port" ] && echo "$port" && return 0
    elif [ "$name_client" = "mihomo" ]; then
        port=$(_mihomo_plain_key redir-port 2>/dev/null) || port=""
        [ -n "$port" ] || port=$(yq 'explode(.) | .redir-port // ""' "$mihomo_config" 2>/dev/null)
        case "$port" in ''|0|*[!0-9]*) port="" ;; esac
        if [ -z "$port" ]; then
            port=$(DSCP_FORCE_TAG="$dscp_force_proxy_tag" DSCP_FORCE_TAG_REDIRECT="${dscp_force_proxy_tag}-redirect" DSCP_FORCE_TAG_TPROXY="${dscp_force_proxy_tag}-tproxy" yq 'explode(.) | .listeners[] | select(.type == "redir" and (.name // "") != strenv(DSCP_FORCE_TAG) and (.name // "") != strenv(DSCP_FORCE_TAG_REDIRECT) and (.name // "") != strenv(DSCP_FORCE_TAG_TPROXY)) | .port // ""' "$mihomo_config" 2>/dev/null | sed -n '/^[1-9][0-9]*$/{p;q;}')
        fi
        case "$port" in ''|0|*[!0-9]*) port="" ;; esac
        [ -n "$port" ] && echo "$port" && return 0
    else
        return 1
    fi
}

# Получение порта для TProxy
get_port_tproxy() {
    if [ "$name_client" = "xray" ]; then
        port=$(get_xray_port_by_mode "tproxy")
        [ -n "$port" ] && echo "$port" && return 0
    elif [ "$name_client" = "mihomo" ]; then
        port=$(_mihomo_plain_key tproxy-port 2>/dev/null) || port=""
        [ -n "$port" ] || port=$(yq 'explode(.) | .tproxy-port // ""' "$mihomo_config" 2>/dev/null)
        case "$port" in ''|0|*[!0-9]*) port="" ;; esac
        if [ -z "$port" ]; then
            port=$(DSCP_FORCE_TAG="$dscp_force_proxy_tag" DSCP_FORCE_TAG_REDIRECT="${dscp_force_proxy_tag}-redirect" DSCP_FORCE_TAG_TPROXY="${dscp_force_proxy_tag}-tproxy" yq 'explode(.) | .listeners[] | select(.type == "tproxy" and (.name // "") != strenv(DSCP_FORCE_TAG) and (.name // "") != strenv(DSCP_FORCE_TAG_REDIRECT) and (.name // "") != strenv(DSCP_FORCE_TAG_TPROXY)) | .port // ""' "$mihomo_config" 2>/dev/null | sed -n '/^[1-9][0-9]*$/{p;q;}')
        fi
        case "$port" in ''|0|*[!0-9]*) port="" ;; esac
        [ -n "$port" ] && echo "$port" && return 0
    else
        return 1
    fi
}

# Получение сети для Redirect
get_network_redirect() {
    if [ "$name_client" = "xray" ]; then
        network=$(get_xray_network_by_mode "redirect")
        [ -n "$network" ] && echo "$network" && return 0
    elif [ "$name_client" = "mihomo" ]; then
        [ -n "$port_redirect" ] && echo "tcp" && return 0
        echo "" && return 0
    else
        return 1
    fi
}

# Получение сети для TProxy
get_network_tproxy() {
    if [ "$name_client" = "xray" ]; then
        network=$(get_xray_network_by_mode "tproxy")
        [ -n "$network" ] && echo "$network" && return 0
    elif [ "$name_client" = "mihomo" ]; then
        if [ -n "$port_redirect" ] && [ -n "$port_tproxy" ]; then
            echo "udp"
        elif [ -z "$port_redirect" ] && [ -n "$port_tproxy" ]; then
            echo "tcp udp"
        else
            echo ""
        fi
        return 0
    else
        return 1
    fi
}

is_valid_single_port() {
    case "$1" in
        ''|*[!0-9]*) return 1 ;;
    esac

    [ "$1" -ge 1 ] && [ "$1" -le 65535 ]
}

normalize_network_list() {
    printf '%s\n' "$1" | tr ',' ' ' | tr -s ' ' '\n' | awk '
        $0 == "tcp" || $0 == "udp" {
            if (!seen[$0]++) {
                order[++count] = $0
            }
        }
        END {
            for (i = 1; i <= count; i++) {
                printf "%s%s", order[i], (i < count ? " " : "")
            }
        }
    '
}

resolve_dscp_force_proxy() {
    dscp_force_proxy_status="inactive"
    dscp_force_proxy_reason=""
    port_dscp_force_proxy=""
    mode_dscp_force_proxy=""
    mode_proxy_full="Other"
    network_dscp_force_proxy=""
    port_dscp_force_proxy_redirect=""
    network_dscp_force_proxy_redirect=""
    port_dscp_force_proxy_tproxy=""
    network_dscp_force_proxy_tproxy=""

    # Регрессия a889bf3: тут был name_policy_full (константа "xkeen_full",
    # никогда не пустая) вместо policy_mark_full (реальный runtime-mark
    # политики) — условие было математически недостижимо.
    # Известное ограничение: в ветке `case "$1" in dscp)` (команда
    # `xkeen -dscp`) policy_mark_full не вычисляется (там нет api_cache_init
    # и get_policy_mark, они есть только внутри proxy_start) — в редком
    # сценарии dscp_enable=on + dscp_force_proxy вручную обнулён в конфиге +
    # активна политика xkeen_full статус в этой ветке CLI может быть
    # неточным. Это существующее ограничение, а не новая регрессия.
    if [ -z "$dscp_force_proxy" ] && [ -z "$policy_mark_full" ]; then
        dscp_force_proxy_status="disabled"
        dscp_force_proxy_reason="метка и политика отключены в конфиге XKeen"
        return 1
    fi

    _refresh_modules_cache
    if ! is_module_loaded xt_dscp; then
        dscp_force_proxy_reason="не загружен модуль xt_dscp"
        return 1
    fi

    find_dscp_force_listener() {
        listener_names="$1"

        dscp_force_proxy_reason=""
        dscp_force_found_tag=""
        dscp_force_found_port=""
        dscp_force_found_mode=""
        dscp_force_found_network=""
        dscp_force_found_proxy=""

        # Быстрый пропуск, если в config.yaml нет ключа listeners:.
        if [ "$(_mihomo_plain_key listeners 2>/dev/null)" = "absent" ]; then
            return 1
        fi

        for listener_name in $listener_names; do
            if ! port_lookup=$(get_mihomo_listener_field_by_name "$listener_name" "port"); then
                dscp_force_proxy_reason="не удалось прочитать актуальную конфигурацию Mihomo"
                return 2
            fi
            if ! mode_lookup=$(get_mihomo_listener_field_by_name "$listener_name" "type"); then
                dscp_force_proxy_reason="не удалось прочитать актуальную конфигурацию Mihomo"
                return 2
            fi
            if ! proxy_lookup=$(get_mihomo_listener_field_by_name "$listener_name" "proxy"); then
                dscp_force_proxy_reason="не удалось прочитать актуальную конфигурацию Mihomo"
                return 2
            fi
            if ! network_raw=$(get_mihomo_listener_network_by_name "$listener_name" "$mode_lookup"); then
                dscp_force_proxy_reason="не удалось прочитать актуальную конфигурацию Mihomo"
                return 2
            fi
            network_lookup=$(normalize_network_list "$network_raw")
            if [ -n "$port_lookup" ] || [ -n "$mode_lookup" ] || [ -n "$proxy_lookup" ]; then
                dscp_force_found_tag="$listener_name"
                dscp_force_found_port="$port_lookup"
                dscp_force_found_mode="$mode_lookup"
                dscp_force_found_network="$network_lookup"
                dscp_force_found_proxy="$proxy_lookup"
                return 0
            fi
        done

        return 1
    }

    find_dscp_force_inbound() {
        mode_lookup="$1"
        tags_lookup="$2"

        dscp_force_found_tag=""
        dscp_force_found_port=""
        dscp_force_found_network=""

        for tag_lookup in $tags_lookup; do
            port_lookup=$(get_xray_port_by_tag_mode "$tag_lookup" "$mode_lookup")
            network_lookup=$(normalize_network_list "$(get_xray_network_by_tag_mode "$tag_lookup" "$mode_lookup")")
            if [ -n "$port_lookup" ] || [ -n "$network_lookup" ]; then
                dscp_force_found_tag="$tag_lookup"
                dscp_force_found_port="$port_lookup"
                dscp_force_found_network="$network_lookup"
                return 0
            fi
        done

        return 1
    }

    validate_dscp_force_listener() {
        validate_mode="$1"
        validate_required_network="$2"
        validate_names="$3"
        validate_label="$4"

        if find_dscp_force_listener "$validate_names"; then
            :
        else
            listener_lookup_status=$?
            if [ "$listener_lookup_status" -eq 2 ]; then
                return 2
            fi
            dscp_force_proxy_reason="не найден ${validate_label} listener для DSCP 61 (ожидается name '${dscp_force_proxy_tag}'"
            case "$validate_mode" in
                redir) dscp_force_proxy_reason="${dscp_force_proxy_reason} или '${dscp_force_proxy_tag}-redirect'" ;;
                tproxy) dscp_force_proxy_reason="${dscp_force_proxy_reason} или '${dscp_force_proxy_tag}-tproxy'" ;;
            esac
            dscp_force_proxy_reason="${dscp_force_proxy_reason}, protocol ${validate_required_network})"
            return 1
        fi

        if [ "$dscp_force_found_mode" != "$validate_mode" ]; then
            # Общее имя (без суффикса) может принадлежать listener'у другого
            # типа: для этой пробы он «не найден», а не ошибка конфигурации.
            if [ "$dscp_force_found_tag" = "$dscp_force_proxy_tag" ]; then
                dscp_force_proxy_reason="listener '${dscp_force_found_tag}' имеет type=${dscp_force_found_mode}, а не ${validate_mode}"
                return 1
            fi
            dscp_force_proxy_reason="listener '${dscp_force_found_tag}' должен иметь type=${validate_mode}"
            return 2
        fi

        if ! is_valid_single_port "$dscp_force_found_port"; then
            dscp_force_proxy_reason="listener '${dscp_force_found_tag}' содержит некорректный порт"
            return 2
        fi

        case " $dscp_force_found_network " in
            *" $validate_required_network "*) ;;
            *)
                dscp_force_proxy_reason="listener '${dscp_force_found_tag}' не поддерживает ${validate_required_network}"
                return 2
                ;;
        esac

        if [ -z "$dscp_force_found_proxy" ]; then
            if ! rule_proxy_lookup=$(get_mihomo_listener_rule_proxy_by_name "$dscp_force_found_tag"); then
                dscp_force_proxy_reason="не удалось прочитать актуальную конфигурацию Mihomo"
                return 2
            fi
            if [ -z "$rule_proxy_lookup" ]; then
                dscp_force_proxy_reason="listener '${dscp_force_found_tag}' должен явно задавать proxy либо иметь правило IN-NAME,${dscp_force_found_tag} в rules"
                return 2
            fi
            dscp_force_found_proxy="$rule_proxy_lookup"
        fi

        return 0
    }

    validate_dscp_force_inbound() {
        validate_mode="$1"
        validate_required_network="$2"
        validate_tags="$3"
        validate_label="$4"

        if ! find_dscp_force_inbound "$validate_mode" "$validate_tags"; then
            dscp_force_proxy_reason="не найден ${validate_label} inbound для DSCP 61 (ожидается tag '${dscp_force_proxy_tag}'"
            case "$validate_mode" in
                redirect) dscp_force_proxy_reason="${dscp_force_proxy_reason} или '${dscp_force_proxy_tag}-redirect'" ;;
                tproxy) dscp_force_proxy_reason="${dscp_force_proxy_reason} или '${dscp_force_proxy_tag}-tproxy'" ;;
            esac
            dscp_force_proxy_reason="${dscp_force_proxy_reason}, protocol ${validate_required_network})"
            return 1
        fi

        if ! is_valid_single_port "$dscp_force_found_port"; then
            dscp_force_proxy_reason="inbound '${dscp_force_found_tag}' содержит некорректный порт"
            return 2
        fi

        case " $dscp_force_found_network " in
            *" $validate_required_network "*) ;;
            *)
                dscp_force_proxy_reason="inbound '${dscp_force_found_tag}' не поддерживает ${validate_required_network}"
                return 2
                ;;
        esac

        return 0
    }

    dscp_force_redirect_names="${dscp_force_proxy_tag}-redirect ${dscp_force_proxy_tag}"
    dscp_force_tproxy_names="${dscp_force_proxy_tag}-tproxy ${dscp_force_proxy_tag}"

    # Режим xkeen_full определяется собственными inbound/listener, а не
    # режимом основной политики xkeen. Проверяем оба типа независимо.
    redirect_status=1
    tproxy_status=1
    case "$name_client" in
        xray)
            validate_dscp_force_inbound "redirect" "tcp" "$dscp_force_redirect_names" "redirect"
            redirect_status=$?
            [ "$redirect_status" -eq 0 ] && port_dscp_force_proxy_redirect="$dscp_force_found_port"
            if [ "$redirect_status" -eq 0 ]; then
                validate_dscp_force_inbound "tproxy" "udp" "$dscp_force_tproxy_names" "tproxy"
                tproxy_status=$?
            else
                validate_dscp_force_inbound "tproxy" "tcp" "$dscp_force_tproxy_names" "tproxy"
                tproxy_status=$?
                if [ "$tproxy_status" -ne 0 ]; then
                    validate_dscp_force_inbound "tproxy" "udp" "$dscp_force_tproxy_names" "tproxy"
                    tproxy_status=$?
                fi
            fi
            ;;
        mihomo)
            validate_dscp_force_listener "redir" "tcp" "$dscp_force_redirect_names" "redirect"
            redirect_status=$?
            if [ "$redirect_status" -eq 0 ]; then
                proxy_dscp_force_proxy_redirect="$dscp_force_found_proxy"
                port_dscp_force_proxy_redirect="$dscp_force_found_port"
            fi
            if [ "$redirect_status" -eq 0 ]; then
                validate_dscp_force_listener "tproxy" "udp" "$dscp_force_tproxy_names" "tproxy"
                tproxy_status=$?
            else
                validate_dscp_force_listener "tproxy" "tcp" "$dscp_force_tproxy_names" "tproxy"
                tproxy_status=$?
                if [ "$tproxy_status" -ne 0 ]; then
                    validate_dscp_force_listener "tproxy" "udp" "$dscp_force_tproxy_names" "tproxy"
                    tproxy_status=$?
                fi
            fi
            if [ "$tproxy_status" -eq 0 ]; then
                proxy_dscp_force_proxy_tproxy="$dscp_force_found_proxy"
            fi
            ;;
        *)
            dscp_force_proxy_reason="функция не поддерживается для ${name_client}"
            return 1
            ;;
    esac

    if [ "$redirect_status" -eq 2 ] || [ "$tproxy_status" -eq 2 ]; then
        return 2
    fi

    if [ "$redirect_status" -eq 0 ]; then
        network_dscp_force_proxy_redirect="tcp"
    fi
    if [ "$tproxy_status" -eq 0 ]; then
        port_dscp_force_proxy_tproxy="$dscp_force_found_port"
        if [ "$redirect_status" -eq 0 ]; then
            network_dscp_force_proxy_tproxy="udp"
        else
            network_dscp_force_proxy_tproxy="$dscp_force_found_network"
        fi
    fi

    if [ "$redirect_status" -eq 0 ] && [ "$tproxy_status" -eq 0 ]; then
        mode_dscp_force_proxy="hybrid"
        mode_proxy_full="Hybrid"
        port_dscp_force_proxy="$port_dscp_force_proxy_tproxy"
        dscp_force_proxy_reason="Hybrid DSCP 61: tcp -> redirect:${port_dscp_force_proxy_redirect}, ${network_dscp_force_proxy_tproxy} -> tproxy:${port_dscp_force_proxy_tproxy}"
    elif [ "$redirect_status" -eq 0 ]; then
        mode_dscp_force_proxy="redirect"
        mode_proxy_full="Redirect"
        port_dscp_force_proxy="$port_dscp_force_proxy_redirect"
        dscp_force_proxy_reason="Redirect DSCP 61: tcp -> redirect:${port_dscp_force_proxy_redirect}"
    elif [ "$tproxy_status" -eq 0 ]; then
        mode_dscp_force_proxy="tproxy"
        mode_proxy_full="TProxy"
        port_dscp_force_proxy="$port_dscp_force_proxy_tproxy"
        dscp_force_proxy_reason="TProxy DSCP 61: ${network_dscp_force_proxy_tproxy} -> tproxy:${port_dscp_force_proxy_tproxy}"
    else
        mode_proxy_full="Other"
        dscp_force_proxy_reason="не найден подходящий inbound/listener для DSCP 61"
        return 1
    fi

    network_dscp_force_proxy=$(normalize_network_list "$network_dscp_force_proxy_redirect $network_dscp_force_proxy_tproxy")
    dscp_force_proxy_status="active"
    return 0
}

configure_dscp_force_proxy() {
    resolve_dscp_force_proxy
    status_code=$?

    if [ "$status_code" -eq 2 ]; then
        log_router "warn" "$dscp_force_proxy_reason"
        log_warning_terminal "
  DSCP force-proxy '${yellow}${dscp_force_proxy_tag}${reset}' найден, но настроен неверно
  ${light_blue}${dscp_force_proxy_reason}${reset}

  Маршрутизация по DSCP ${green}${dscp_force_proxy}${reset} ${red}отключена${reset}"
    fi

    return 0
}

print_dscp_force_proxy_status() {
    port_redirect=$(get_port_redirect)
    network_redirect=$(get_network_redirect)
    port_tproxy=$(get_port_tproxy)
    network_tproxy=$(get_network_tproxy)
    mode_proxy=$(get_mode_proxy)

    resolve_dscp_force_proxy >/dev/null 2>&1

    # Проверка DSCP 61
    if [ "$dscp_force_proxy_status" = "active" ]; then
        echo -e "  DSCP ${green}${dscp_force_proxy}${reset}: ${green}активно${reset} (${light_blue}${dscp_force_proxy_reason}${reset})"
    elif [ "$dscp_force_proxy_status" = "disabled" ]; then
        echo -e "  DSCP 61 force proxy: ${yellow}отключено${reset} (${light_blue}${dscp_force_proxy_reason}${reset})"
    else
        echo -e "  DSCP ${green}${dscp_force_proxy}${reset}: ${red}не активно${reset} (${light_blue}${dscp_force_proxy_reason}${reset})"
    fi

    # Проверка DSCP 62
    if [ -n "$dscp_exclude" ]; then
        echo -e "  DSCP ${green}$dscp_exclude${reset}: ${green}активно${reset} (${light_blue}исключение из проксирования${reset})"
    else
        echo -e "  DSCP ${green}$dscp_exclude${reset}: ${red}не активно${reset}"
    fi

    # Проверка DSCP 63
    if [ -n "$dscp_proxy" ]; then
        echo -e "  DSCP ${green}$dscp_proxy${reset}: ${green}активно${reset} (${light_blue}проксирование по системым правилам${reset})"
    else
        echo -e "  DSCP ${green}$dscp_proxy${reset}: ${red}не активно${reset}"
    fi
}

# Получение портов исключения из статических пробросов
get_api_exclude_ports() {
    api_redir_result=""

    if [ -n "$api_static_json" ]; then
        api_redir_result=$(printf '%s' "$api_static_json" | jq -r '
          if type == "array" then
            [
              .[] |
              select(type == "object" and .disable != true and .port != null) |
              if has("end-port") and .["end-port"] != null then
                "\(.port):\(.["end-port"])"
              else
                (.port | tostring)
              end |
              select(. != "80" and . != "443")
            ] |
            sort |
            join(",")
          else empty end' 2>/dev/null)
    fi

    echo "$api_redir_result"
}


# Получение исключенных портов
get_port_exclude() {
    port_exclude_redirect=""
    port_exclude_result=""

    port_exclude_redirect=$(get_api_exclude_ports)

    if [ -n "$port_exclude" ]; then
        if [ -n "$port_exclude_redirect" ]; then
            port_exclude_result="$port_exclude,$port_exclude_redirect"
        else
            port_exclude_result="$port_exclude"
        fi
    else
        port_exclude_result="$port_exclude_redirect"
    fi

    port_exclude_result=$(printf '%s\n' "$port_exclude_result" | tr -dc '0-9,:' | tr -s ',' | sed 's/^,//; s/,$//')
    echo "$port_exclude_result"
}

# Получение исключений IPv4.
get_exclude_ip4() {
    [ "$iptables_supported" != "true" ] && return
    printf '%s\n' "$ipv4_exclude" | awk '{ for (i = 1; i <= NF; i++) if (!seen[$i]++) { printf "%s%s", sep, $i; sep = " " } }'
}

# Получение исключений IPv6. Результат — в глобальных переменных:
#   ipv6_exclude_static  — WAN IPv6 роутера + статический ipv6_exclude;
#   ipv6_local_prefixes  — делегированные глобальные префиксы локальных сетей.
get_exclude_ip6() {
    ipv6_local_prefixes=""
    ipv6_exclude_static=""
    [ "$ip6tables_supported" != "true" ] && return
    # RCI может пометить ULA-префикс как global=true. ULA уже покрыт статическим
    # fc00::/7, поэтому динамическими исключениями становятся только активные
    # глобальные unicast-префиксы (2000::/3) длиной /48../64.
    ipv6_local_prefixes=$(curl_api "${url_server}/${url_prefixes}" 2>/dev/null |
        jq -r 'if type == "object" and (.prefix | type) == "array" then
            .prefix[]? |
            select(type == "object" and .global == true and
                (.prefix | type) == "string" and
                ((."valid-lifetime" == "infinite") or
                 ((."valid-lifetime" | tonumber? // 0) | (. > 0 and floor == .)))) |
            .prefix
        else empty end' 2>/dev/null | awk -F/ '
        function valid_group(s) {
            return length(s) > 0 && length(s) <= 4 && s ~ /^[0-9a-fA-F]+$/
        }
        function valid_address(addr, n, p, tmp, halves, left_n, right_n, i) {
            if (addr !~ /^[0-9a-fA-F:]+$/ || index(addr, ":") == 0) return 0
            if (index(addr, "::") > 0) {
                tmp = addr
                sub(/::/, "@", tmp)
                if (index(tmp, "::") > 0) return 0
                split(tmp, halves, "@")
                left_n = halves[1] == "" ? 0 : split(halves[1], left, ":")
                right_n = halves[2] == "" ? 0 : split(halves[2], right, ":")
                if (left_n + right_n >= 8) return 0
                for (i = 1; i <= left_n; i++) if (!valid_group(left[i])) return 0
                for (i = 1; i <= right_n; i++) if (!valid_group(right[i])) return 0
                return 1
            }
            n = split(addr, p, ":")
            if (n != 8) return 0
            for (i = 1; i <= n; i++) if (!valid_group(p[i])) return 0
            return 1
        }
        NF == 2 && $2 ~ /^[0-9]+$/ && $2 >= 48 && $2 <= 64 &&
            substr(tolower($1), 1, 1) ~ /^[23]$/ && valid_address($1) { print $0 }
        ' | awk -v static="${ipv6_exclude}" '
            BEGIN {
                n = split(static, items, /[[:space:]]+/)
                for (i = 1; i <= n; i++) if (items[i] != "") seen[items[i]] = 1
            }
            !seen[$0]++ { print $0 }
        ')

    ipv6_exclude_static=$(printf '%s\n' "${ipv6_exclude}" |
        tr ' ' '\n' | awk 'NF && !seen[$0]++' | tr '\n' ' ' | sed 's/^ //; s/ $//')

}

validate_api_policy_response() {
    [ -n "$api_policy_json" ] || return 1
    printf '%s' "$api_policy_json" | jq -e '
        if type == "array" then
            all(.[]; type == "object" and (.description | type == "string"))
        elif type == "object" and (has("status") | not) then
            all(to_entries[]; (.value | type) == "object" and (.value.description | type) == "string")
        else
            false
        end
    ' >/dev/null 2>&1
}

should_reset_policy_mark() {
    [ -z "$(get_policy_mark "$1")" ] && validate_api_policy_response
}

# Получение метки политики
get_policy_mark() {
    _mark=""
    if [ -n "$api_policy_json" ] && [ -n "$1" ]; then
        _mark=$(printf '%s' "$api_policy_json" | jq -r --arg pname "$1" 'if type == "array" then .[] else .[] end | select((.description // "" | ascii_downcase) == ($pname | ascii_downcase)) | .mark // empty' 2>/dev/null)
    fi

    if [ -n "$_mark" ]; then
        printf '0x%s\n' "$_mark"
    else
        printf '\n'
    fi
}

hex_mark_to_decimal() {
    mark="$1"
    mark="${mark#0x}"
    mark="${mark#0X}"

    case "$mark" in
        ''|*[!0-9a-fA-F]*) return 1 ;;
    esac

    printf '%s\n' "$mark" | awk '
        BEGIN { digits = "0123456789abcdef" }
        {
            value = 0
            mark = tolower($0)
            for (i = 1; i <= length(mark); i++) {
                digit = substr(mark, i, 1)
                pos = index(digits, digit)
                if (pos == 0) {
                    exit 1
                }
                value = value * 16 + pos - 1
            }
            printf "%.0f\n", value
        }
    '
}

# Атомарная синхронизация ipset xkeen_deny_mac с текущим состоянием hotspot API.
# Идемпотентна: создаёт основной набор при первом вызове, в дальнейшем
# наполняет tmp-набор и делает ipset swap. Вызывается на старте XKeen и
# на каждой netfilter.d/schedule.d-инвокации — это даёт динамику без
# `xkeen -restart` при работе Keenetic-расписаний (родительский контроль).
sync_deny_mac_ipset() {
    command -v ipset >/dev/null 2>&1 || return 1
    ipset create "$name_ipset_deny_mac" hash:mac -exist 2>/dev/null || return 1
    _xkeen_deny_tmp="${name_ipset_deny_mac}_tmp_$$"
    ipset create "$_xkeen_deny_tmp" hash:mac -exist 2>/dev/null || return 1
    ipset flush "$_xkeen_deny_tmp" >/dev/null 2>&1 || return 1
    _xkeen_hotspot_json=$(curl_api "${url_server}/${url_hotspot}" 2>/dev/null)
    if [ -z "$_xkeen_hotspot_json" ]; then
        # Сбой RCI/curl: не swap'аем пустой tmp поверх живого набора —
        # иначе родительский контроль «Без интернета» снимается до следующего успеха.
        ipset destroy "$_xkeen_deny_tmp" 2>/dev/null
        unset _xkeen_deny_tmp _xkeen_hotspot_json
        return 1
    fi
    if ! printf '%s' "$_xkeen_hotspot_json" | jq -e '
        if type == "array" then true
        elif type == "object" and (.host | type) == "array" then true
        else false
        end
    ' >/dev/null 2>&1; then
        log_router "warn" "Некорректный ответ hotspot API; $name_ipset_deny_mac оставлен без изменений"
        ipset destroy "$_xkeen_deny_tmp" 2>/dev/null
        unset _xkeen_deny_tmp _xkeen_hotspot_json
        return 1
    fi

    _xkeen_deny_entries=$(mktemp 2>/dev/null) || {
        ipset destroy "$_xkeen_deny_tmp" 2>/dev/null
        unset _xkeen_deny_tmp _xkeen_hotspot_json
        return 1
    }
    _xkeen_deny_commands="${_xkeen_deny_entries}.restore"
    if ! printf '%s' "$_xkeen_hotspot_json" | jq -r '
        ((.host // . // []) |
         (if type == "array" then .[] else . end)) |
        select((.access // "") == "deny" and (.mac // "") != "") |
        .mac
    ' 2>/dev/null > "$_xkeen_deny_entries"; then
        rm -f "$_xkeen_deny_entries" "$_xkeen_deny_commands"
        ipset destroy "$_xkeen_deny_tmp" 2>/dev/null
        unset _xkeen_deny_tmp _xkeen_hotspot_json _xkeen_deny_entries _xkeen_deny_commands
        return 1
    fi
    tr '[:lower:]' '[:upper:]' < "$_xkeen_deny_entries" | \
        awk -v set="$_xkeen_deny_tmp" '/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/ {print "add " set " " $0 " -exist"}' > "$_xkeen_deny_commands" || {
            rm -f "$_xkeen_deny_entries" "$_xkeen_deny_commands"
            ipset destroy "$_xkeen_deny_tmp" 2>/dev/null
            unset _xkeen_deny_tmp _xkeen_hotspot_json _xkeen_deny_entries _xkeen_deny_commands
            return 1
        }
    _xkeen_deny_rc=1
    if ipset restore -exist < "$_xkeen_deny_commands"; then
        if ipset swap "$_xkeen_deny_tmp" "$name_ipset_deny_mac" 2>/dev/null; then
            _xkeen_deny_rc=0
        else
            log_router "warn" "Не удалось заменить $name_ipset_deny_mac после hotspot API"
        fi
    else
        log_router "warn" "Не удалось восстановить $name_ipset_deny_mac из hotspot API"
    fi
    ipset destroy "$_xkeen_deny_tmp" 2>/dev/null
    rm -f "$_xkeen_deny_entries" "$_xkeen_deny_commands"
    unset _xkeen_deny_tmp _xkeen_hotspot_json _xkeen_deny_entries _xkeen_deny_commands
    return "$_xkeen_deny_rc"
}

# Получаем пользовательские политики
get_user_policies() {
    [ ! -f "$xkeen_config" ] && return
    _xkeen_cached_json | jq -r '.xkeen.policy[]? | "\(.name)|\(.port // "")" ' 2>/dev/null
}

# Проверка на конфликт имен политик
check_policy_name_conflict() {
    if [ -f "$xkeen_config" ]; then
        conflict=$(_xkeen_cached_json | jq -r \
          --arg main "$name_policy" \
          --arg full "$name_policy_full" \
          '[ .xkeen.policy[] | select((.name | ascii_downcase) == ($main | ascii_downcase) or (.name | ascii_downcase) == ($full | ascii_downcase)) | .name ] | join(", ")' 2>/dev/null)

        if [ -n "$conflict" ]; then
            log_router "err" "Ошибка конфигурации: Имя политики в xkeen.json совпадает с зарезервированным"
            log_error_terminal "
  Имя пользовательской политики совпадает с зарезервированным: '${light_blue}${conflict}${reset}'
  Устраните конфликт политик в файле '${yellow}xkeen.json${reset}'

  Запуск ${yellow}XKeen${reset} ${red}отменен${reset}
"
        fi
    fi
}

# Получаем порты пользовательских политик
resolve_user_policies() {
    [ -f "$xkeen_config" ] && [ -n "$api_policy_json" ] || return

    api_exclude_ports=$(get_api_exclude_ports)

    # Получаем сопоставленные политики одним вызовом jq
    matched_policies=$(printf '%s' "$api_policy_json" | jq -r --argjson user_cfg "$(_xkeen_cached_json)" '
        ($user_cfg.xkeen.policy // []) as $up |
        .[] as $api |
        $up[] | 
        select(
            (.name // "" | ascii_downcase) == 
            ($api.description // "" | ascii_downcase)
        ) |
        "\(.name)|\($api.mark // "")|\(.port // "")|\(.pbr // false)"
    ' 2>/dev/null)

    [ -z "$matched_policies" ] && return

    # Обрабатываем каждую политику в одном цикле
    echo "$matched_policies" | while IFS='|' read -r pname mark pports pbr; do
        # "pbr": true - политика только поставляет mark (для PBR / bypass),
        # перехват клиентов не создаётся (режим none).
        if [ "$pbr" = "true" ]; then
            [ -n "$mark" ] && echo "${pname}|${mark}|none|"
            continue
        fi
        if [ -z "$pports" ]; then
            # Порты не указаны -> режим "all" (все порты)
            if [ -n "$api_exclude_ports" ]; then
                echo "${pname}|${mark}|exclude|${api_exclude_ports}"
            else
                echo "${pname}|${mark}|all|"
            fi
        else
            case "$pports" in
                !*) mode="exclude"; ports="${pports#!}"
                    [ -n "$api_exclude_ports" ] && ports="${ports:+$ports,}$api_exclude_ports" ;;
                *) mode="include"; ports="$pports"
                    if [ "$file_dns" = "true" ] && [ "$proxy_dns" = "on" ]; then
                        case ",$ports," in
                            *,$port_dns,*) ;;
                            *) ports="$port_dns,$ports" ;;
                        esac
                    fi
                    ;;
            esac

            clean_ports=$(validate_and_clean_ports "$ports")
            [ -n "$clean_ports" ] && echo "${pname}|${mark}|${mode}|${clean_ports}"
        fi
    done
}

# Получение режима прокси-клиента
get_mode_proxy() {
    if [ -n "$port_redirect" ] && [ -n "$port_tproxy" ]; then
        mode_proxy="Hybrid"
    elif [ -n "$port_tproxy" ]; then
        mode_proxy="TProxy"
    elif [ -n "$port_redirect" ]; then
        mode_proxy="Redirect"
    else
        mode_proxy="Other"
    fi
    echo "$mode_proxy"
}

# Настройка брандмауэра
# Entware may lack the formatter for Keenetic's ndmmark. -L tolerates
# unknown matches. Use numbers only for reads, never for deletion.
_xkeen_tagged_snapshot() {
    local listing records kind chain number rule again
    listing=$("$1" -w -t "$2" -nL --line-numbers) || return 1
    records=$(printf '%s\n' "$listing" | awk -v tag="$comment_tag" '
        $1 == "Chain" {
            c=$2
            if (c=="PREROUTING") pre=1
            if (c=="OUTPUT") out=1
            print "chain", c
            next
        }
        (c=="PREROUTING" || c=="OUTPUT" || c=="_NDM_HOTSPOT_DNSREDIR") &&
        index($0, "/* " tag " */") {
            if ($1 !~ /^[1-9][0-9]*$/) exit 1
            print "rule", c, $1
        }
        END { if (!pre || !out) exit 1 }
    ') || return 1
    while read -r kind chain number; do
        case "$kind" in
            chain) printf '%s\n' "-N $chain" ;;
            rule)
                rule=$("$1" -w -t "$2" -S "$chain" "$number") || return 1
                case "$rule " in
                    "-A $chain "*" --comment $comment_tag "*|"-A $chain "*" --comment \"$comment_tag\" "*) ;;
                    *) return 1 ;;
                esac
                printf '%s\n' "$rule" ;;
        esac
    done <<EOF
$records
EOF
    again=$("$1" -w -t "$2" -nL --line-numbers) || return 1
    [ "$again" = "$listing" ]
}

configure_firewall() {
    # Пишем во временный файл и атомарно подменяем: иначе DHCP renew
    # посреди генерации вызывает пустой/обрезанный proxy.sh.
    _hook_live="$file_netfilter_hook"
    _hook_tmp="${_hook_live}.tmp.$$"
    rm -f "$_hook_tmp"
    file_netfilter_hook="$_hook_tmp"

    # Pre-evaluate dynamic variables
    get_exclude_ip6
    val_exclude_ip6_static="$ipv6_exclude_static"
    val_exclude_ip6_local="$ipv6_local_prefixes"
    val_exclude_ip4="$(get_exclude_ip4)"

    cat > "$file_netfilter_hook" <<'EOL'
#!/bin/sh
# XKeen: Auto-generated file. DO NOT EDIT!
PATH="/opt/bin:/opt/sbin:/sbin:/bin:/usr/sbin:/usr/bin"
_xkeen_secure_rundir() {
    d="/tmp/.xkeen"
    if [ -e "$d" ] && [ ! -d "$d" ]; then rm -f "$d" 2>/dev/null; fi
    if [ -d "$d" ]; then
        set -- $(ls -ldn "$d" 2>/dev/null)
        if [ "$3" = "0" ] && [ "${1%[.+]}" = "drwx------" ]; then
            printf '%s' "$d"
            return 0
        fi
        rm -rf "$d" 2>/dev/null
    fi
    [ -d "$d" ] || mkdir -m 700 "$d" 2>/dev/null || return 1
    chmod 700 "$d" 2>/dev/null || return 1
    printf '%s' "$d"
}
_xkeen_rundir=$(_xkeen_secure_rundir) || exit 1
[ -f "$_xkeen_rundir/ready" ] || exit 0
[ -f "$_xkeen_rundir/ks.hold" ] && exit 0
case "${table:-}" in filter|raw) exit 0 ;; esac
EOL

    # Securely inject variables into the script
    # ${val//\'/...} — намеренная bash-совместимая экспансия: busybox ash по умолчанию собран с CONFIG_ASH_BASH_COMPAT=y и в upstream (shell/ash.c), и в Entware (Config-defaults.in).
    # POSIX-замена printf|sed уже пробовалась и дважды откатывалась апстримом (e3c0d54→c28e73d, PR #44): лишний форк на каждый из ~40 вызовов за генерацию хука (KN-3812: 5.01s→4.78s без него), плюс command substitution обрезает trailing \n, чего parameter expansion не делает.
    # Не переоткрывать без багрепорта с реального устройства, где expansion фактически не работает.
    inject_var() {
        local name="$1"
        local val="$2"
        local safe_val
        safe_val="${val//\'/\'\\\'\'}"
        printf "%s='%s'\n" "$name" "$safe_val" >> "$file_netfilter_hook"
    }

    inject_var name_client "$name_client"
    inject_var name_app "$name_app"
    inject_var name_profile "$name_profile"
    inject_var mode_proxy "$mode_proxy"
    inject_var mode_proxy_full "$mode_proxy_full"
    inject_var network_redirect "$network_redirect"
    inject_var network_tproxy "$network_tproxy"
    inject_var networks "$networks"
    inject_var name_chain "$name_chain"
    inject_var port_redirect "$port_redirect"
    inject_var port_tproxy "$port_tproxy"
    inject_var port_dscp_force_proxy "$port_dscp_force_proxy"
    inject_var port_dscp_force_proxy_redirect "$port_dscp_force_proxy_redirect"
    inject_var port_dscp_force_proxy_tproxy "$port_dscp_force_proxy_tproxy"
    inject_var port_donor "$port_donor"
    inject_var port_exclude "$port_exclude"
    inject_var policy_mark "$policy_mark"
    inject_var policy_mark_full "$policy_mark_full"
    inject_var comment_tag "$comment_tag"
    inject_var comment "$comment"
    inject_var custom_mark "$custom_mark"
    inject_var nfqws_mark "$nfqws_mark"
    inject_var dscp_exclude "$dscp_exclude"
    inject_var dscp_proxy "$dscp_proxy"
    inject_var fakeip_redirect "$fakeip_redirect"
    inject_var fakeip_range "$fakeip_range"
    inject_var dscp_force_proxy "$dscp_force_proxy"
    inject_var dscp_force_proxy_tag "$dscp_force_proxy_tag"
    inject_var mode_dscp_force_proxy "$mode_dscp_force_proxy"
    inject_var network_dscp_force_proxy "$network_dscp_force_proxy"
    inject_var network_dscp_force_proxy_redirect "$network_dscp_force_proxy_redirect"
    inject_var network_dscp_force_proxy_tproxy "$network_dscp_force_proxy_tproxy"
    inject_var user_policies "$user_policies"
    inject_var bypass_policies "$bypass_policies"
    inject_var table_redirect "$table_redirect"
    inject_var table_tproxy "$table_tproxy"
    inject_var table_mark "$table_mark"
    inject_var table_id "$table_id"
    inject_var file_dns "$file_dns"
    inject_var arm_cpu "$arm_cpu"
    inject_var file_ca "$file_ca"
    inject_var proxy_dns "$proxy_dns"
    inject_var port_dns "$port_dns"
    inject_var proxy_router "$proxy_router"
    inject_var directory_configs_app "$directory_configs_app"
    inject_var directory_xray_config "$directory_xray_config"
    inject_var directory_xray_asset "$directory_xray_asset"
    inject_var iptables_supported "$iptables_supported"
    inject_var ip6tables_supported "$ip6tables_supported"
    inject_var arm64_fd "$arm64_fd"
    inject_var other_fd "$other_fd"
    inject_var aghfix "$aghfix"
    inject_var aghport "$aghport"
    inject_var ipv6_proxy "$ipv6_proxy"
    inject_var ipv4_proxy "$ipv4_proxy"
    inject_var val_exclude_ip6_static "$val_exclude_ip6_static"
    inject_var val_exclude_ip6_local "$val_exclude_ip6_local"
    inject_var val_exclude_ip4 "$val_exclude_ip4"
    inject_var name_ipset_deny_mac "$name_ipset_deny_mac"
    inject_var url_server "$url_server"
    inject_var url_hotspot "$url_hotspot"
    inject_var rci_token "$rci_token"
    inject_var ru_exclude_ipv4 "$ru_exclude_ipv4"
    inject_var ru_exclude_ipv6 "$ru_exclude_ipv6"
    inject_var log_dir "$log_dir"
    inject_var xkeen_config "$xkeen_config"
    # GOMEMLIMIT для respawn mihomo внутри хука (вычислен при генерации)
    apply_gomemlimit
    inject_var gomemlimit_value "$gomemlimit_value"
    inject_var killswitch "$killswitch"
    inject_var allow_noisp "$allow_noisp"
    inject_var renew_clients "${renew_clients:-}"
    inject_var renew_policy_direct "${renew_policy_direct:-}"

    # Share the read-only compatibility path with the generated hook.
    if ! sed -n '/^_xkeen_tagged_snapshot() {$/,/^}$/p' "$0" >> "$file_netfilter_hook" ||
       ! grep -q '^_xkeen_tagged_snapshot() {' "$file_netfilter_hook"; then
        rm -f "$file_netfilter_hook"
        file_netfilter_hook="$_hook_live"
        return 1
    fi

    # Встраиваем _xkeen_journal в proxy.sh без зависимости от /opt/sbin/.xkeen
    sed -n '/^_xkeen_journal() {$/,/^}$/p; /^_lock_reap() {$/,/^}$/p; /^_lock_drop() {$/,/^}$/p; /^strip_json_comments() {$/,/^}$/p; /^_xkeen_cached_json() {$/,/^}$/p; /^_apply_core_env() {$/,/^}$/p' "$0" >> "$file_netfilter_hook"

    cat >> "$file_netfilter_hook" <<'EOL'

# Перезапуск скрипта
restart_script() {
    exec /bin/sh "$0" "$@"
}

log_router() {
    _xkeen_journal "$xkeen_config" "$log_dir/xkeen" "$name_app" "$1" "$2"
}

# Дубль функции: см. также top-level копию в 04_register_init.sh и
# 01_info_common.sh:curl_api — правь все три места синхронно.
curl_api() {
    if [ -n "$rci_token" ]; then
        curl --noproxy '*' --connect-timeout 2 -m 5 -kfsS -H "X-Ndma-Tkn: $rci_token" "$@"
    else
        curl --noproxy '*' --connect-timeout 2 -m 5 -kfsS "$@"
    fi
}

# Весь сгенерированный netfilter-хук (proxy.sh) — один compound-оператор
# if/then/else/fi (открытие здесь, `else` и `fi` на нулевом уровне
# вложенности ниже, обе ветки целиком, все функции внутри). ash обязан
# полностью разобрать его на каждое событие netfilter.d/schedule.d,
# прежде чем начать что-либо исполнять — в т.ч. fast-path выход
# _xkeen_rules_intact ниже: он экономит только исполнение, не разбор.
proxy_pids() {
    if [ "$name_client" != "xray" ]; then
        pidof "$name_client"
        return
    fi
    for _proxy_pid in $(pidof "$name_client"); do
        if tr '\000' '\n' 2>/dev/null < "/proc/$_proxy_pid/cmdline" | awk '
            NR == 2 { command = $0 }
            /^--?(test|dump)(=true)?$/ { oneshot = 1 }
            END {
                running = NR == 1 || command == "run" || (command ~ /^-/ && command !~ /^--?(h|help|version)$/)
                exit !(running && !oneshot)
            }
        '; then
            printf '%s\n' "$_proxy_pid"
        fi
    done
}

proxy_status() { [ -n "$(proxy_pids)" ]; }

if proxy_status; then

    # Сериализация прогонов хука. NDM вызывает netfilter.d конкурентно —
    # по событию на каждую пересобранную (type, table) пару, плюс schedule.d.
    # Два параллельных прогона опасны: delete-list строится по снапшоту
    # iptables-save, и restore соседа может отвергнуть весь блоб целиком.
    # mkdir — единственный атомарный lock в busybox-ash. Не дождались за
    # ~5 с — держатель уже применил актуальное состояние, выходим; если
    # правила всё же не целы, следующее событие NDM их доставит.
    _xkeen_nf_lock="$_xkeen_rundir/netfilter.lock.d"
    _xkeen_lock_owned=""
    _lock_try=0
    while [ "$_lock_try" -lt 50 ]; do
        if mkdir "$_xkeen_nf_lock" 2>/dev/null; then
            _xkeen_lock_owned=1
            printf '%s\n' "$$" > "$_xkeen_nf_lock/pid" || { rm -rf "$_xkeen_nf_lock"; _xkeen_lock_owned=''; exit 1; }
            trap '_lock_drop "$_xkeen_nf_lock" "$$"' EXIT
            trap 'exit 1' INT TERM HUP
            break
        fi
        _lock_pid=$(cat "$_xkeen_nf_lock/pid" 2>/dev/null)
        if [ -n "$_lock_pid" ] && ! kill -0 "$_lock_pid" 2>/dev/null; then
            _lock_reap "$_xkeen_nf_lock" "$_lock_pid" && continue
        elif [ -z "$_lock_pid" ]; then
            _lock_reap "$_xkeen_nf_lock" "" && continue
        fi
        _lock_try=$((_lock_try + 1))
        usleep 100000 2>/dev/null || sleep 1
    done
    [ -n "$_xkeen_lock_owned" ] || exit 1
    # Повторная проверка под lock: enable_killswitch пишет ks.hold до снятия
    # lock, поэтому прогон, ждавший замок, увидит его здесь (trap EXIT снимет lock).
    [ -f "$_xkeen_rundir/ks.hold" ] && exit 0

    # Динамическая синхронизация ipset с deny-MAC из hotspot API.
    # Закрывает обход built-in политики «Без доступа в интернет» при включенном
    # проксировании: PREROUTING на эти MAC делает RETURN до TPROXY, пакет идёт
    # в FORWARD, где штатно дропается NDM-цепочкой _NDM_HOTSPOT_FWD.
    # Хук перезапускается NDM при netfilter rewrite, schedule.d дёргает этот же
    # скрипт на start/stop расписаний — список MAC всегда актуален.
    # Вызывается ПОСЛЕ _xkeen_apply: NDM к моменту вызова хука уже снёс
    # xkeen-цепочки, и каждая миллисекунда до их восстановления — окно, в
    # котором проксируемый трафик идёт мимо политики. curl к hotspot API
    # (до 2+5 c таймаутов) в этом окне недопустим; правилам достаточно,
    # чтобы ipset существовал — членство синхронизируется после.
    _xkeen_sync_deny_mac_ipset() {
        [ "${_XKEEN_DENY_MAC_SYNCED:-0}" = "1" ] && return 0
        command -v ipset >/dev/null 2>&1 || return 0
        ipset create "$name_ipset_deny_mac" hash:mac -exist 2>/dev/null || return 0
        _tmp="${name_ipset_deny_mac}_tmp_$$"
        ipset create "$_tmp" hash:mac -exist 2>/dev/null || return 1
        if ! ipset flush "$_tmp" >/dev/null 2>&1; then
            ipset destroy "$_tmp" 2>/dev/null
            return 1
        fi
        _hjson=$(curl_api "${url_server}/${url_hotspot}" 2>/dev/null)
        if [ -z "$_hjson" ]; then
            # Сбой curl/RCI: не затираем живой deny-MAC пустым набором.
            ipset destroy "$_tmp" 2>/dev/null
            return 0
        fi
        if ! printf '%s' "$_hjson" | jq -e '
            if type == "array" then true
            elif type == "object" and (has("status") | not) and (.host | type) == "array" then true
            else false
            end
        ' >/dev/null 2>&1; then
            log_router "warn" "Некорректный ответ hotspot API; $name_ipset_deny_mac оставлен без изменений"
            ipset destroy "$_tmp" 2>/dev/null
            return 1
        fi

        _entries=$(printf '%s' "$_hjson" | jq -r '
            ((.host // . // []) |
             (if type == "array" then .[] else . end)) |
            select((.access // "") == "deny" and (.mac // "") != "") |
            .mac
        ' 2>/dev/null) || {
            ipset destroy "$_tmp" 2>/dev/null
            return 1
        }
        _commands=$(printf '%s\n' "$_entries" | awk -v set="$_tmp" \
            '/^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$/ {print "add " set " " toupper($0) " -exist"}') || {
            ipset destroy "$_tmp" 2>/dev/null
            return 1
        }
        _deny_rc=1
        if printf '%s\n' "$_commands" | ipset restore -exist; then
            if ipset swap "$_tmp" "$name_ipset_deny_mac" 2>/dev/null; then
                _deny_rc=0
            else
                log_router "warn" "Не удалось заменить $name_ipset_deny_mac после hotspot API"
            fi
        else
            log_router "warn" "Не удалось восстановить $name_ipset_deny_mac из hotspot API"
        fi
        ipset destroy "$_tmp" 2>/dev/null
        return "$_deny_rc"
    }
    command -v ipset >/dev/null 2>&1 && ipset create "$name_ipset_deny_mac" hash:mac -exist 2>/dev/null

    # Снять nf-lock до медленного curl (deny-MAC) / exit: иначе соседние
    # события NDM ждут ~5 с и уходят с exit 0, не восстановив цепочки.
    _xkeen_release_nf_lock() {
        if [ -n "$_xkeen_lock_owned" ]; then
            _lock_drop "$_xkeen_nf_lock" "$$" || exit 1
            _xkeen_lock_owned=""
            trap - EXIT INT TERM HUP
        fi
    }

    # Аккумулируем правила в строки, применяем атомарно одним
    # iptables-restore --noflush на (family, table) в _xkeen_apply.
    # Сохраняем семантику старого ipt() для всех существующих helper'ов.
    _xkeen_v4_nat_rules=""
    _xkeen_v4_mangle_rules=""
    _xkeen_v6_nat_rules=""
    _xkeen_v6_mangle_rules=""

    ipt() {
        [ "$family" = "iptables" ] && [ "$iptables_supported" != "true" ] && return 0
        [ "$family" = "ip6tables" ] && [ "$ip6tables_supported" != "true" ] && return 0

        case "$1" in
            -A|-I|-D)
                _line=$*
                case "${family}_${table}" in
                    iptables_nat)     _xkeen_v4_nat_rules="${_xkeen_v4_nat_rules}${_line}
" ;;
                    iptables_mangle)  _xkeen_v4_mangle_rules="${_xkeen_v4_mangle_rules}${_line}
" ;;
                    ip6tables_nat)    _xkeen_v6_nat_rules="${_xkeen_v6_nat_rules}${_line}
" ;;
                    ip6tables_mangle) _xkeen_v6_mangle_rules="${_xkeen_v6_mangle_rules}${_line}
" ;;
                esac
                return 0
                ;;
            *)
                # Прочие операции (-F, -X) - в реальный iptables.
                if [ "$family" = "iptables" ]; then
                    iptables -w -t "$table" "$@"
                else
                    ip6tables -w -t "$table" "$@"
                fi
                return $?
                ;;
        esac
    }

    _xkeen_use_divert() {
        [ "$1" = "$table_tproxy" ] || return 1
        if [ -n "$port_tproxy" ]; then
            case "$network_tproxy" in
                *tcp*) return 0 ;;
            esac
        fi
        if [ -n "$port_dscp_force_proxy_tproxy" ]; then
            case "$network_dscp_force_proxy_tproxy" in
                *tcp*) return 0 ;;
            esac
        fi
        return 1
    }

    # Применяет аккумулированные правила одной таблицы атомарно через
    # iptables-restore --noflush. Custom chain $name_chain flush'ится
    # объявлением ":$name_chain -" перед добавлением новых правил.
    _xkeen_apply_table() {
        _family="$1"
        _table="$2"
        _rules_var="$3"

        eval "_rules=\${$_rules_var}"
        [ -z "$_rules" ] && return 0

        # В Hybrid пересборка nat может понадобиться при целых правилах TProxy.
        local _recover_udp_family=""
        if [ "$_table" = "$table_tproxy" ] && ! _xkeen_table_intact "$_family" "$_table"; then
            case "$_family" in
                iptables) _recover_udp_family=ipv4 ;;
                ip6tables) _recover_udp_family=ipv6 ;;
            esac
        fi

        # Удаляем устаревшие xkeen-tagged правила из built-in/system chain'ов
        # (PREROUTING, OUTPUT, _NDM_HOTSPOT_DNSREDIR), правила из самой $name_chain
        # игнорируются - там ":chain -" в blob их сам flush'ит.
        save_cmd=""
        [ "$_family" = "iptables" ] && [ "$iptables_supported" = "true" ] && save_cmd="iptables-save"
        [ "$_family" = "ip6tables" ] && [ "$ip6tables_supported" = "true" ] && save_cmd="ip6tables-save"
        [ -z "$save_cmd" ] && { _deletes=""; return; }

        _restore_cmd="iptables-restore"
        [ "$_family" = "ip6tables" ] && _restore_cmd="ip6tables-restore"

        # Отказ restore = таблица осталась без правил xkeen до следующего
        # события netfilter, молча. До двух повторных попыток с нарастающей
        # паузой закрывают гонку с параллельной модификацией таблицы
        # (delete-list пересобирается по свежему снапшоту iptables-save на
        # каждой попытке); стойкий отказ уходит в syslog — иначе
        # диагностировать «прокси молча перестал перехватывать» нечем.
        _attempt=1
        _max_attempts=3
        while :; do
            local _saved
            if ! _saved=$("$save_cmd" -t "$_table" 2>/dev/null) ||
               ! printf '%s\n' "$_saved" | grep -qx COMMIT; then
                _saved=$(_xkeen_tagged_snapshot "$_family" "$_table") || {
                    if [ "$_attempt" -lt "$_max_attempts" ]; then
                        usleep $((200000 * _attempt)) 2>/dev/null || sleep "$_attempt"
                        _attempt=$((_attempt + 1))
                        continue
                    fi
                    log_router "err" "Cannot read $_family $_table for restore"
                    return 1
                }
            fi
            _deletes=$(printf '%s\n' "$_saved" | awk \
                -v tag="$comment_tag" \
                -v c1="$name_chain" \
                -v c2="${name_chain}_out" \
                -v c3="${name_chain}_force" \
                -v c4="${name_chain}_divert" \
                -v ks="${name_chain}_killswitch" '
                index($0, tag) &&
                $1 == "-A" &&
                $2 != c1 &&
                $2 != c2 &&
                $2 != c3 &&
                $2 != c4 &&
                $2 != ks &&
                index($0, "-j " ks) == 0 {
                    sub(/^-A /, "-D ")
                    print
                }
            ')

            _blob=$( {
                printf '*%s\n' "$_table"
                printf ':%s -\n' "$name_chain"
                { [ -n "$port_dscp_force_proxy" ] || [ -n "$policy_mark_full" ]; } && printf ':%s_force -\n' "$name_chain"
                [ "$proxy_router" = "on" ] && printf ':%s_out -\n' "$name_chain"
                _xkeen_use_divert "$_table" && printf ':%s_divert -\n' "$name_chain"
                [ -n "$_deletes" ] && printf '%s\n' "$_deletes"
                printf '%s' "$_rules"
                printf 'COMMIT'
            } )

            _restore_err=$(printf '%s\n' "$_blob" | "$_restore_cmd" --noflush 2>&1) && {
                [ "$_attempt" -gt 1 ] && \
                log_router "notice" "$_restore_cmd $_table: applied on retry $_attempt"
                break
            }
            if [ "$_attempt" -ge "$_max_attempts" ]; then
                log_router "err" "$_restore_cmd --noflush failed for $_table after $_attempt attempts: $(printf '%s' "$_restore_err" | head -n1)"
                return 1
            fi
            usleep $((200000 * _attempt)) 2>/dev/null || sleep "$_attempt"
            _attempt=$((_attempt + 1))
        done
        if [ -n "$_recover_udp_family" ]; then
            _xkeen_udp_conntrack_families="$_xkeen_udp_conntrack_families $_recover_udp_family"
        fi
        return 0
    }

    # Порядок: сначала mangle (TPROXY, UDP — самая чувствительная к паузе часть:
    # потоки игр/голоса), затем nat (REDIRECT, TCP). Применение nat (iptables-save,
    # awk, restore) не должно задерживать восстановление mangle: пока цепочки
    # нет, пакеты установленных UDP-потоков уходят мимо TPROXY.
    # Jump Kill-switch delete-list не удаляет: он снимается здесь и только
    # когда применились все таблицы, иначе часть трафика пошла бы напрямую.
    _xkeen_unlink_killswitch() {
        _uk_chain="${name_chain}_killswitch"
        for _uk_fam in iptables ip6tables; do
            if [ "$_uk_fam" = "iptables" ] && [ "$iptables_supported" != "true" ]; then continue; fi
            if [ "$_uk_fam" = "ip6tables" ] && [ "$ip6tables_supported" != "true" ]; then continue; fi
            "$_uk_fam" -w -t mangle -nL "$_uk_chain" >/dev/null 2>&1 || continue
            while "$_uk_fam" -w -t mangle -D PREROUTING $comment -j "$_uk_chain" >/dev/null 2>&1; do :; done
            _uk_rules=$("$_uk_fam" -w -t mangle -nL PREROUTING 2>/dev/null) || {
                log_router "err" "Не удалось проверить jump Kill-switch в $_uk_fam"
                continue
            }
            if printf '%s\n' "$_uk_rules" | grep -Eq "^${_uk_chain}[[:space:]]"; then
                log_router "err" "Не удалось снять jump Kill-switch в $_uk_fam после восстановления правил"
                continue
            fi
            "$_uk_fam" -w -t mangle -F "$_uk_chain" >/dev/null 2>&1 || :
            "$_uk_fam" -w -t mangle -X "$_uk_chain" >/dev/null 2>&1 || :
        done
    }

    # Reuse the generated IPv4 RETURN conditions, including GeoIP override.
    # This runs only on a cache miss. Never save the Direct token in ctmark.
    _renew_classify() {
        [ -n "$renew_clients" ] || return 0
        local direct wan_devs lan_nets
        wan_devs=$(ip -4 route show table all default 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="dev") print $(i+1)}' | sort -u)
        lan_nets=$(ip -4 route show table main 2>/dev/null | awk -v w="$wan_devs" '
            BEGIN { n=split(w, a, "\n"); for(i=1;i<=n;i++) if(a[i]!="") is_wan[a[i]]=1 }
            $1 ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+(\/[0-9]+)?$/ && $1 != "0.0.0.0/0" {
                dev=""
                for(i=1;i<=NF;i++) if($i=="dev"){dev=$(i+1); break}
                if(dev!="" && !is_wan[dev]) print $1
            }' | sort -u)
        direct=$(printf '%s\n%s\n%s\n' "$_xkeen_v4_nat_rules" "===mangle===" "$_xkeen_v4_mangle_rules" |
            awk -v clients="$renew_clients" -v chain="$name_chain" -v tag="$comment_tag" \
                -v force="$dscp_force_proxy" -v full="$policy_mark_full" -v mode="$mode_proxy" -v tmark="$table_mark" \
                -v ports="$port_donor" -v proxy="$dscp_proxy" -v pmark="$policy_mark" \
                -v upol="${user_policies:-}" -v pdmap="${renew_policy_direct:-}" -v lannets="$lan_nets" '
            BEGIN {
                n=split(clients, client, "\n")
                if (force=="") force=61
                guard=" -m dscp ! --dscp " force
                if (full!="") guard=guard " -m connmark ! --mark " full
                pguard=(pmark!="" ? " -m mark --mark " pmark : "")
                proto=(mode=="Hybrid" ? "tcp" : "")
                ln=split(lannets, larr, "\n")
                for(i=1;i<=ln;i++) if (larr[i]!="") is_lan[larr[i]]=1
                has_pdmap=(pdmap!="")
                if (has_pdmap) {
                    pn=split(pdmap, parr, "\n")
                    for(i=1;i<=pn;i++) {
                        if (split(parr[i], pf, " ") == 3) pt_tok[tolower(pf[1])]=pf[3]
                    }
                }
            }
            function emit(condition, lan, tok,   i,p,line,target) {
                if (condition=="" || seen[condition]++) return
                target=(lan ? "0x584b004c" : (tok!="" ? tok : "0x584b0044"))
                for(i=1;i<=n;i++) {
                    split(client[i],p," ")
                    line="-A PREROUTING -i " p[2] " -s " p[1] " -m mark ! --mark " tmark " " condition " -m comment --comment " tag " -j MARK --set-mark "
                    if (lan) local_rules=local_rules line target "\n"
                    else print line target
                }
            }
            function emit_port_complement(plist, mguard, tok,   count,port,chunks,used,i,cost) {
                if (plist=="") return
                count=split(plist,port,","); chunks=""; used=0
                for(i=1;i<=count;i++) {
                    cost=(index(port[i],":") ? 2 : 1)
                    if (used+cost>15) used=0
                    chunks=chunks (used ? "," : " -m multiport ! --dports ") port[i]
                    used+=cost
                }
                if (proxy!="") chunks=chunks " -m dscp ! --dscp " proxy
                emit("-p tcp" mguard chunks guard, 0, tok)
                emit("-p udp" mguard chunks guard, 0, tok)
            }
            /^===mangle===/ { proto=(mode=="Hybrid" ? "udp" : ""); next }
            $2==chain && $NF=="RETURN" {
                sub(/^-[AI] [^ ]+ (1 )?/,"")
                sub(/ -m comment .*/,"")
                if (/^-m dscp --dscp [0-9]+$/) {
                    if ($NF!=force) emit(pguard " " $0 (full!="" ? " -m connmark ! --mark " full : ""))
                    next
                }
                if (!/^-m set / && !/^-d /) next
                if (proto!="" && / -p / && !index($0," -p " proto " ")) next
                prefix=(proto!="" && !/ -p / ? "-p " proto " " : "")
                lan=($2=="10.0.0.0/8" || $2=="172.16.0.0/12" || $2=="192.168.0.0/16" || $2=="169.254.0.0/16")
                if (lan) {
                    if (ln > 0) next
                    emit(prefix $0, 1)
                } else {
                    emit(prefix pguard " " $0 guard, 0)
                }
            }
            $2=="PREROUTING" && $NF=="RETURN" && / -m multiport / {
                sub(/^-A PREROUTING /,"")
                sub(/ -m comment .*/,"")
                emit(pguard " " $0 guard)
            }
            END {
                # Only directly connected non-WAN kernel subnets get Local token.
                for (net in is_lan) emit("-d " net, 1)
                # Complement of global donor list for main policy.
                emit_port_complement(ports, pguard, "0x584b0044")
                # Complement of per-policy include ports for additional policies,
                # using each policy own Direct token (fail-closed if unmapped).
                if (upol!="") {
                    un=split(upol, uarr, "\n")
                    pidx=0
                    for(i=1;i<=un;i++) {
                        split(uarr[i], f, "|")
                        if (f[2]=="") continue
                        pidx++
                        if (pidx>255) continue
                        if (f[3]=="include" && f[4]!="") {
                            pmk=tolower(f[2])
                            if (has_pdmap) {
                                utok=pt_tok[pmk]
                                if (utok=="") continue
                            } else {
                                utok=sprintf("0x584b44%02x", pidx)
                            }
                            emit_port_complement(f[4], " -m mark --mark 0x" f[2], utok)
                            emit_port_complement(f[4], " -m mark --mark 0x0 -m connmark --mark 0x" f[2], utok)
                        }
                    }
                }
                printf "%s", local_rules
            }') || return 1
        [ -n "$direct" ] || return 1
        # Run before port-exclusion RETURNs. A matching packet still goes
        # through normal REDIRECT/TPROXY and the firmware firewall.
        # A restore-mark must not overwrite this packet's Direct decision.
        # Neither token may be copied into conntrack by a save-mark rule.
        _xkeen_v4_mangle_rules=$(printf '%s' "$_xkeen_v4_mangle_rules" |
            sed 's/ -j CONNMARK / -m mark ! --mark 0x584b0044\/0xfffffff7 -m mark ! --mark 0x584b4400\/0xffffff00 -j CONNMARK /') || return 1
        local _ppe_rules="" _fastnat_state=""
        if [ -r /proc/sys/net/netfilter/nf_conntrack_fastnat ]; then
            read -r _fastnat_state < /proc/sys/net/netfilter/nf_conntrack_fastnat 2>/dev/null || true
        fi
        if [ "$_fastnat_state" != "0" ] && iptables -w -t mangle -j PPE --help >/dev/null 2>&1; then
            _ppe_rules=$(printf '%s\n' "$renew_clients" | awk -v tag="$comment_tag" '
                NF >= 2 { print "-A PREROUTING -i " $2 " -s " $1 " -m comment --comment " tag " -j PPE" }
            ')
        fi
        _xkeen_v4_mangle_rules="${_ppe_rules:+$_ppe_rules
}$direct
$_xkeen_v4_mangle_rules
"
    }

    _xkeen_apply() {
        _xkeen_udp_conntrack_families=""
        _apply_rc=0
        if [ "$iptables_supported" = "true" ]; then
            _xkeen_apply_table iptables mangle _xkeen_v4_mangle_rules || _apply_rc=1
        fi
        if [ "$ip6tables_supported" = "true" ]; then
            _xkeen_apply_table ip6tables mangle _xkeen_v6_mangle_rules || _apply_rc=1
        fi
        if [ "$iptables_supported" = "true" ]; then
            _xkeen_apply_table iptables nat _xkeen_v4_nat_rules || _apply_rc=1
        fi
        if [ "$ip6tables_supported" = "true" ]; then
            _xkeen_apply_table ip6tables nat _xkeen_v6_nat_rules || _apply_rc=1
        fi
        [ "$_apply_rc" -eq 0 ] && _xkeen_unlink_killswitch
        return "$_apply_rc"
    }

    # Пока NDM держит цепочки снесёнными, пакет установленного UDP-потока
    # может уйти по FORWARD, и его забрать сетевой ускоритель (PPE): дальше
    # поток идёт мимо netfilter и после возврата правил не восстанавливается.
    # Удаление conntrack-записи заставляет следующий пакет пройти через
    # xkeen-цепочку заново и снимает offload-запись.
    # TPROXY-потоки помечены в conntrack меткой $table_mark (CONNMARK --save-mark
    # в xkeen-цепочке), поэтому удаляем записи именно по ней: NAT-нутые
    # DIRECT-потоки (метки NDM) и собственные потоки роутера (mark 0) не
    # затрагиваются. Сбрасываем только UDP и только для семейств, у которых
    # отсутствовавшие правила TProxy успешно восстановлены.
    _xkeen_flush_udp_conntrack() {
        [ -n "$_xkeen_udp_conntrack_families" ] || return 0
        command -v conntrack >/dev/null 2>&1 || return 0
        local _ct_family
        for _ct_family in $_xkeen_udp_conntrack_families; do
            conntrack -D -f "$_ct_family" -p udp -m "$(( table_mark ))" >/dev/null 2>&1 || true
        done
    }

    # Одно правило-исключение для подсети.
    # $3=true — подсеть локальная: при включённом перехвате DNS
    # порт, определённый в $port_dns не исключается, чтобы DNS-пакеты
    # доходили до TProxy/Redirect. Иначе — безусловный RETURN.
    add_exclude_rule() {
        _ex_chain="$1"
        _ex_net="$2"
        _ex_dns_split="$3"

        _ex_mode="$mode_proxy"
        case "$_ex_chain" in
            "${name_chain}_force") _ex_mode="$mode_proxy_full" ;;
        esac
        if [ "$_ex_dns_split" = "true" ] && [ "$file_dns" = "true" ] && [ "$proxy_dns" = "on" ] && [ "$_ex_chain" != "${name_chain}_out" ]; then
            case "$table/$_ex_mode" in
                mangle/TProxy)
                    ipt -A "$_ex_chain" -d "$_ex_net" -p tcp ! --dport $port_dns $comment -j RETURN >/dev/null 2>&1
                    ipt -A "$_ex_chain" -d "$_ex_net" -p udp ! --dport $port_dns $comment -j RETURN >/dev/null 2>&1
                    ;;
                mangle/Hybrid)
                    ipt -A "$_ex_chain" -d "$_ex_net" -p tcp --dport $port_dns $comment -j RETURN >/dev/null 2>&1
                    ipt -A "$_ex_chain" -d "$_ex_net" -p udp ! --dport $port_dns $comment -j RETURN >/dev/null 2>&1
                    ;;
                nat/Hybrid)
                    ipt -A "$_ex_chain" -d "$_ex_net" -p tcp ! --dport $port_dns $comment -j RETURN >/dev/null 2>&1
                    ipt -A "$_ex_chain" -d "$_ex_net" -p udp --dport $port_dns $comment -j RETURN >/dev/null 2>&1
                    ;;
                nat/Redirect)
                    ipt -A "$_ex_chain" -d "$_ex_net" -p tcp ! --dport $port_dns $comment -j RETURN >/dev/null 2>&1
                    ;;
                *)
                    ipt -A "$_ex_chain" -d "$_ex_net" $comment -j RETURN >/dev/null 2>&1
                    ;;
            esac
        else
            ipt -A "$_ex_chain" -d "$_ex_net" $comment -j RETURN >/dev/null 2>&1
        fi
    }

    # Добавление правил-исключений
    add_exclude_rules() {
        chain="$1"
        for exclude in $exclude_list; do
            case "$exclude" in
                10.0.0.0/8|172.16.0.0/12|192.168.0.0/16|fc00::/7|fe80::/10)
                    add_exclude_rule "$chain" "$exclude" true
                    ;;
                *)
                    # Остальные исключения (WAN роутера, 224.0.0.0/4, 100.64.0.0/10,
                    # 255.255.255.255, IPv6 ff00::/8 и пользовательские адреса) ставятся
                    # без учёта DNS.
                    add_exclude_rule "$chain" "$exclude" false
                    ;;
            esac
        done

        # Делегированные глобальные префиксы локальных сетей — как fc00::/7 и fe80::/10.
        for exclude in $local_exclude_list; do
            add_exclude_rule "$chain" "$exclude" true
        done
    }

    add_ipset_exclude() {
        base_set="$1"
        set_type="${2:-hash:net}"

        if [ "$family" = "ip6tables" ]; then
            set_name="${base_set}6"
            ipset_family="inet6"
        else
            set_name="$base_set"
            ipset_family="inet"
        fi

        case " $_xk_sets_done " in
            *" $set_name "*) ;;
            *)
                ipset list -n "$set_name" >/dev/null 2>&1 || ipset create "$set_name" "$set_type" family "$ipset_family" -exist || return
                _xk_sets_done="$_xk_sets_done $set_name"
                ;;
        esac

        ipt -I "$chain" 1 -m set --match-set "$set_name" dst $comment -j RETURN >/dev/null 2>&1

        if [ "$base_set" = "user_exclude" ]; then
            ipt -I "$chain" 1 -m set --match-set "$set_name" src $comment -j RETURN >/dev/null 2>&1
        fi
    }

    add_geo_exclude() {
        if [ "$family" = "ip6tables" ]; then
            geo_set="geo_exclude6"
            override_set="geo_override6"
            ipset_family="inet6"
        else
            geo_set="geo_exclude"
            override_set="geo_override"
            ipset_family="inet"
        fi

        case " $_xk_sets_done " in
            *" $geo_set "*) ;;
            *)
                ipset list -n "$geo_set" >/dev/null 2>&1 || ipset create "$geo_set" hash:net family "$ipset_family" -exist
                ipset list -n "$override_set" >/dev/null 2>&1 || ipset create "$override_set" hash:net family "$ipset_family" -exist
                _xk_sets_done="$_xk_sets_done $geo_set"
                ;;
        esac

        ipt -I "$chain" 1 -m set --match-set "$geo_set" dst -m set ! --match-set "$override_set" dst $comment -j RETURN >/dev/null 2>&1
    }

    add_reply_return() {
        ipt -A "$chain" -m conntrack --ctdir REPLY -m mark ! --mark "$table_mark" $comment -j RETURN >/dev/null 2>&1
    }

    # Добавление правил iptables
    add_ipt_rule() {
        family="$1"
        table="$2"
        chain="$3"
        shift 3
        [ "$family" = "iptables" ] && [ "$iptables_supported" = "false" ] && return
        [ "$family" = "ip6tables" ] && [ "$ip6tables_supported" = "false" ] && return

        # Custom chain создаётся/flush'ится одной строкой ":$name_chain -" в blob,
        # поэтому ни -nL guard, ни -N не нужны - всегда заполняем body.
        add_exclude_rules "$chain"

        if [ "$table" = "$table_tproxy" ]; then
            if [ "$mode_proxy" = "Hybrid" ]; then
                set -- -p udp -m conntrack --ctstate ESTABLISHED,RELATED $comment -j CONNMARK --restore-mark
            else
                set -- -m conntrack --ctstate ESTABLISHED,RELATED $comment -j CONNMARK --restore-mark
            fi
            ipt -I "$chain" 1 "$@" >/dev/null 2>&1
        fi

        case "$mode_proxy" in
            Hybrid)
                if [ "$table" = "$table_redirect" ]; then
                    ipt -I "$chain" 1 -m conntrack --ctstate DNAT $comment -j RETURN >/dev/null 2>&1
                    add_ipset_exclude ext_exclude hash:ip
                    add_ipset_exclude wan_exclude hash:ip
                    add_ipset_exclude user_exclude hash:net
                    add_geo_exclude
                    ipt -A "$chain" -p tcp $comment -j REDIRECT --to-port "$port_redirect" >/dev/null 2>&1
                else
                    ipt -I "$chain" 1 -m conntrack --ctstate DNAT $comment -j RETURN >/dev/null 2>&1
                    ipt -I "$chain" 1 -m conntrack --ctstate INVALID $comment -j RETURN >/dev/null 2>&1
                    add_ipset_exclude ext_exclude hash:ip
                    add_ipset_exclude wan_exclude hash:ip
                    add_ipset_exclude user_exclude hash:net
                    add_geo_exclude
                    ipt -A "$chain" -p udp -m socket --transparent $comment -j MARK --set-mark "$table_mark" >/dev/null 2>&1
                    add_reply_return
                    ipt -A "$chain" -p udp -m mark ! --mark 0 $comment -j CONNMARK --save-mark >/dev/null 2>&1
                    ipt -A "$chain" -p udp $comment -j TPROXY --on-ip "$proxy_ip" --on-port "$port_tproxy" --tproxy-mark "$table_mark" >/dev/null 2>&1
                fi
                ;;
            TProxy)
                ipt -I "$chain" 1 -m conntrack --ctstate DNAT $comment -j RETURN >/dev/null 2>&1
                ipt -I "$chain" 1 -m conntrack --ctstate INVALID $comment -j RETURN >/dev/null 2>&1
                add_ipset_exclude ext_exclude hash:ip
                add_ipset_exclude wan_exclude hash:ip
                add_ipset_exclude user_exclude hash:net
                add_geo_exclude
                for net in $network_tproxy; do
                    ipt -A "$chain" -p "$net" -m socket --transparent $comment -j MARK --set-mark "$table_mark" >/dev/null 2>&1
                done
                add_reply_return
                for net in $network_tproxy; do
                    ipt -A "$chain" -p "$net" -m mark ! --mark 0 $comment -j CONNMARK --save-mark >/dev/null 2>&1
                    ipt -A "$chain" -p "$net" $comment -j TPROXY --on-ip "$proxy_ip" --on-port "$port_tproxy" --tproxy-mark "$table_mark" >/dev/null 2>&1
                done
                ;;
            Redirect)
                ipt -I "$chain" 1 -m conntrack --ctstate DNAT $comment -j RETURN >/dev/null 2>&1
                add_ipset_exclude ext_exclude hash:ip
                add_ipset_exclude wan_exclude hash:ip
                add_ipset_exclude user_exclude hash:net
                add_geo_exclude
                for net in $network_redirect; do
                    ipt -A "$chain" -p "$net" $comment -j REDIRECT --to-port "$port_redirect" >/dev/null 2>&1
                done
                ;;
            *) exit 0 ;;
        esac

        if [ -n "$dscp_exclude" ]; then
            fakeip_skip=""
            [ "$fakeip_redirect" = "on" ] && [ "$family" = "iptables" ] && fakeip_skip="! -d $fakeip_range"
            for dscp in $dscp_exclude; do
                ipt -I "$chain" $fakeip_skip -m dscp --dscp "$dscp" $comment -j RETURN >/dev/null 2>&1
            done
        fi

        # xkeen_full/DSCP force-proxy обрабатывается отдельной chain'ой
        # xkeen_force. Выходим из основной chain по ВСЕМ протоколам force-mode:
        # режимы xkeen и xkeen_full могут различаться, а REDIRECT/TPROXY
        # основной политики не должен перехватить пакет раньше force-chain.
        if [ -n "$policy_mark_full" ]; then
            for net in $network_dscp_force_proxy; do
                ipt -I "$chain" 1 -p "$net" -m connmark --mark "$policy_mark_full" $comment -j RETURN >/dev/null 2>&1
            done
        fi

        if [ -n "$dscp_force_proxy" ]; then
            for net in $network_dscp_force_proxy; do
                ipt -I "$chain" 1 -p "$net" -m dscp --dscp "$dscp_force_proxy" $comment -j RETURN >/dev/null 2>&1
            done
        fi
    }

    add_force_ipt_rule() {
        family="$1"
        table="$2"
        chain="$3"

        [ "$family" = "iptables" ] && [ "$iptables_supported" = "false" ] && return
        [ "$family" = "ip6tables" ] && [ "$ip6tables_supported" = "false" ] && return

        if [ "$table" = "$table_redirect" ]; then
            [ -n "$port_dscp_force_proxy_redirect" ] || return
        elif [ "$table" = "$table_tproxy" ]; then
            [ -n "$port_dscp_force_proxy_tproxy" ] || return
        else
            return
        fi

        add_exclude_rules "$chain"
        add_ipset_exclude wan_exclude hash:ip

        ipt -I "$chain" 1 -m conntrack --ctstate DNAT $comment -j RETURN >/dev/null 2>&1
        ipt -I "$chain" 1 -m conntrack --ctstate INVALID $comment -j RETURN >/dev/null 2>&1

        if [ "$table" = "$table_redirect" ]; then
            for net in $network_dscp_force_proxy_redirect; do
                ipt -A "$chain" -p "$net" $comment -j REDIRECT --to-port "$port_dscp_force_proxy_redirect" >/dev/null 2>&1
            done
        else
            ipt -I "$chain" 1 -m conntrack --ctstate ESTABLISHED,RELATED $comment -j CONNMARK --restore-mark >/dev/null 2>&1
            for net in $network_dscp_force_proxy_tproxy; do
                ipt -A "$chain" -p "$net" -m socket --transparent $comment -j MARK --set-mark "$table_mark" >/dev/null 2>&1
            done
            add_reply_return
            for net in $network_dscp_force_proxy_tproxy; do
                ipt -A "$chain" -p "$net" -m mark ! --mark 0 $comment -j CONNMARK --save-mark >/dev/null 2>&1
                ipt -A "$chain" -p "$net" $comment -j TPROXY --on-ip "$proxy_ip" --on-port "$port_dscp_force_proxy_tproxy" --tproxy-mark "$table_mark" >/dev/null 2>&1
            done
        fi

        # Расскомментируйте блок если необходимо
        # учитывать DSCP 62 в политике xkeen_full
        # if [ -n "$dscp_exclude" ]; then
            # for dscp in $dscp_exclude; do
                # ipt -I "$chain" -m dscp --dscp "$dscp" $comment -j RETURN
            # done
        # fi
    }

    # Настройка таблицы маршрутов
    configure_route() {
        case "$mode_proxy $mode_proxy_full" in
            *TProxy*|*Hybrid*) ;;
            *) return 0 ;;
        esac
        ip_version="$1"

        # Определяем таблицу маршрутизации
        if [ -n "$policy_mark" ]; then
            policy_table=$(ip -"$ip_version" rule show | awk -v policy="$policy_mark" '
                function norm(v) { v=tolower(v); sub(/^0x0*/, "", v); return "x" v }
                !/blackhole/ {
                    mark=table=""
                    for (j=1; j<NF; j++) {
                        if ($j=="fwmark") mark=$(j+1)
                        if ($j=="lookup") table=$(j+1)
                    }
                    sub(/\/.*/, "", mark)
                    if (mark!="" && table!="" && norm(mark)==norm(policy)) {print table; exit}
                }')
        fi
        source_table="${policy_table:-main}"

        # Проверяем есть ли default маршрут
        check_default() {
            if [ "$ip_version" = "6" ] && ! ip -6 route show default 2>/dev/null | grep -q .; then
                return 0
            fi
            if [ "$source_table" = "main" ]; then
                ip -"$ip_version" route show default 2>/dev/null | grep -q '^default'
            else
                ip -"$ip_version" route show table "$policy_table" 2>/dev/null | grep -E '^default ' | grep -vq 'unreachable'
            fi
        }

        attempts=0
        max_attempts=4
        until { [ "$allow_noisp" = "on" ] && [ "$source_table" != "main" ]; } || check_default; do
            attempts=$((attempts + 1))
            if [ "$attempts" -ge "$max_attempts" ]; then
                [ "$ip_version" = "4" ] && : > "$_xkeen_rundir/noinet"
                return 1
            fi
            sleep 1
        done
        [ "$ip_version" = "4" ] && rm -f "$_xkeen_rundir/noinet"

        # NDM при netfilter rewrite (в т.ч. на каждый DHCP renew) не трогает
        # ни ip rule, ни table $table_id — безусловный flush ниже рвал
        # установленные TProxy-потоки без причины. Если целевое состояние
        # (local default + копия non-default маршрутов source_table + fwmark
        # rule) уже действует — не трогаем. Любое расхождение -> полная
        # пересборка, как раньше.
        # -o: многопутевой маршрут занимает несколько строк (nexthop ...), по
        # отдельности они не добавляются; "\" — разделитель строк в этом выводе.
        _cur_routes=$(ip -o -"$ip_version" route show table "$table_id" 2>/dev/null) || _cur_routes=""
        _source_routes=$(ip -o -"$ip_version" route show table "$source_table" 2>/dev/null) || return 1
        _cur_routes=$(printf '%s\n' "$_cur_routes" | sed -e 's/\\//g' -e 's/ linkdown//g' -e 's/ dead//g' -e 's/ expires [0-9]*sec//g')
        _want_routes=$(printf '%s\n' "$_source_routes" | grep -v '^default\|^unreachable\|^blackhole\|^fe80:' | sed -e 's/\\//g' -e 's/ linkdown//g' -e 's/ dead//g' -e 's/ expires [0-9]*sec//g')
        if [ -n "$_cur_routes" ] && \
           printf '%s\n' "$_cur_routes" | grep -q '^local default dev lo' && \
           [ "$(printf '%s\n' "$_cur_routes" | grep -v '^local default dev lo' | sort)" = \
             "$(printf '%s\n' "$_want_routes" | sort)" ] && \
           ip -"$ip_version" rule show 2>/dev/null | grep -Eq "fwmark $table_mark lookup ${table_id}([[:space:]]|$)"; then
            return 0
        fi

        ip -"$ip_version" rule del fwmark "$table_mark" lookup "$table_id" >/dev/null 2>&1 || :
        ip -"$ip_version" route flush table "$table_id" >/dev/null 2>&1 || [ -z "$_cur_routes" ] || return 1
        ip -"$ip_version" route add local default dev lo table "$table_id" >/dev/null 2>&1 || return 1
        # Отказ одного маршрута не должен оставлять TProxy без fwmark-правила.
        _cr_rc=0
        while read -r route_line; do
            [ -n "$route_line" ] || continue
            ip -"$ip_version" route add table "$table_id" $route_line >/dev/null 2>&1 || _cr_rc=1
        done <<ROUTES
$_want_routes
ROUTES
        ip -"$ip_version" rule add fwmark "$table_mark" lookup "$table_id" >/dev/null 2>&1 || return 1
        _cur_routes=$(ip -"$ip_version" route show table "$table_id" 2>/dev/null) || return 1
        printf '%s\n' "$_cur_routes" | grep -q '^local default dev lo' || return 1
        ip -"$ip_version" rule show 2>/dev/null | grep -Eq "fwmark $table_mark lookup ${table_id}([[:space:]]|$)" || return 1
        return "$_cr_rc"
    }

    # Создание множественных правил multiport
    add_multiport_rules() {
        family="$1"
        table="$2"
        net="$3"
        mark="$4"
        ports="$5"
        target="$6"
        rule_chain="${7:-PREROUTING}"

        [ -z "$ports" ] && return

        remaining="$ports"
        while [ -n "$remaining" ]; do
            chunk=""
            chunk_len=0
            while [ "$chunk_len" -lt 7 ] && [ -n "$remaining" ]; do
                port="${remaining%%,*}"
                case "$remaining" in
                    *,*) remaining="${remaining#*,}" ;;
                    *) remaining="" ;;
                esac
                chunk="${chunk:+$chunk,}$port"
                chunk_len=$((chunk_len + 1))
            done
            [ -z "$chunk" ] && break
            if [ -n "$mark" ]; then
                set -- -m connmark --mark "$mark" -m conntrack ! --ctstate INVALID -p "$net" -m multiport --dports "$chunk" $comment -j "$target"
            else
                set -- -m conntrack ! --ctstate INVALID -p "$net" -m multiport --dports "$chunk" $comment -j "$target"
            fi
            ipt -A "$rule_chain" "$@" >/dev/null 2>&1
        done
    }

    # Добавление цепочек PREROUTING
    add_prerouting() {
        family="$1"
        table="$2"

        # MAC-bypass для built-in «Без доступа в интернет»: RETURN из PREROUTING
        # до xkeen-jumps, пакет минует TPROXY/REDIRECT/MARK и попадает в FORWARD,
        # где NDM-цепочка _NDM_HOTSPOT_FWD его дропнет штатно. -m mac --mac-source
        # видит L2-MAC только для устройств в одном broadcast-домене с роутером
        # (LAN/Wi-Fi/guest-bridge); за L3-VLAN правило безвредно неактивно.
        ipt -I PREROUTING 1 -m set --match-set "$name_ipset_deny_mac" src $comment -j RETURN >/dev/null 2>&1

        if _xkeen_use_divert "$table"; then
            divert_chain="${name_chain}_divert"
            ipt -A "$divert_chain" $comment -j MARK --set-mark "$table_mark" >/dev/null 2>&1
            ipt -A "$divert_chain" $comment -j ACCEPT >/dev/null 2>&1
            ipt -A PREROUTING -p tcp -m socket --transparent $comment -j "$divert_chain" >/dev/null 2>&1
        fi

        if [ "$table" = "$table_redirect" ] && [ -n "$port_dscp_force_proxy_redirect" ] && [ -n "$dscp_force_proxy" ]; then
            for force_net in $network_dscp_force_proxy_redirect; do
                set -- -m conntrack ! --ctstate INVALID -p "$force_net" -m dscp --dscp "$dscp_force_proxy" $comment -j "${name_chain}_force"
                ipt -A PREROUTING "$@" >/dev/null 2>&1
            done
        fi

        if [ "$table" = "$table_tproxy" ] && [ -n "$port_dscp_force_proxy_tproxy" ] && [ -n "$dscp_force_proxy" ]; then
            for force_net in $network_dscp_force_proxy_tproxy; do
                set -- -m conntrack ! --ctstate INVALID -p "$force_net" -m dscp --dscp "$dscp_force_proxy" $comment -j "${name_chain}_force"
                ipt -A PREROUTING "$@" >/dev/null 2>&1
            done
        fi

        # xkeen_full использует отдельный набор протоколов и собственный режим.
        if [ -n "$policy_mark_full" ]; then
            case "$table/$mode_proxy_full" in
                nat/Redirect|nat/Hybrid)
                    for force_net in $network_dscp_force_proxy_redirect; do
                        set -- -m connmark --mark "$policy_mark_full" -m conntrack ! --ctstate INVALID -p "$force_net" $comment -j "${name_chain}_force"
                        ipt -A PREROUTING "$@" >/dev/null 2>&1
                    done
                    ;;
                mangle/TProxy|mangle/Hybrid)
                    for force_net in $network_dscp_force_proxy_tproxy; do
                        set -- -m connmark --mark "$policy_mark_full" -m conntrack ! --ctstate INVALID -p "$force_net" $comment -j "${name_chain}_force"
                        ipt -A PREROUTING "$@" >/dev/null 2>&1
                    done
                    ;;
            esac
        fi

        for net in $networks; do
            case "$table/$mode_proxy" in
                nat/Redirect|nat/Hybrid|mangle/TProxy|mangle/Hybrid) ;;
                *) continue ;;
            esac
            if [ "$mode_proxy" = "Hybrid" ]; then
                [ "$table" = "nat"    ] && [ "$net" != "tcp" ] && continue
                [ "$table" = "mangle" ] && [ "$net" != "udp" ] && continue
            fi

            proto_match="-p $net"
            all_ports_proto_match="$proto_match"

            if [ "$fakeip_redirect" = "on" ] && [ "$family" = "iptables" ]; then
                set -- -d "$fakeip_range" -m conntrack ! --ctstate INVALID $proto_match $comment -j "$name_chain"
                ipt -A PREROUTING "$@" >/dev/null 2>&1
            fi

            for dscp in $dscp_proxy; do
                set -- -m conntrack ! --ctstate INVALID $proto_match -m dscp --dscp "$dscp" $comment -j "$name_chain"
                ipt -A PREROUTING "$@" >/dev/null 2>&1
            done

            if [ "$proxy_router" = "on" ]; then
                set -- -i lo -m mark --mark "$table_mark" $proto_match $comment -j "$name_chain"
                ipt -A PREROUTING "$@" >/dev/null 2>&1
            fi

            # Пользовательские политики из xkeen.json
            # Heredoc вместо echo|while - while должен исполниться в parent shell,
            # чтобы аккумуляторы _xkeen_*_rules в ipt() модифицировались в нужном scope.
            while IFS='|' read -r pname pmark pmode pports; do
                [ -z "$pmark" ] && continue

                pmark=$(echo "$pmark" | tr -d ' \r\n')
                pmode=$(echo "$pmode" | tr -d ' \r\n')
                pports=$(echo "$pports" | tr -d ' \r\n')

                if [ "$pmode" = "all" ]; then
                    set -- -m connmark --mark 0x"$pmark" -m conntrack ! --ctstate INVALID $all_ports_proto_match $comment -j "$name_chain"
                    ipt -A PREROUTING "$@" >/dev/null 2>&1
                elif [ "$pmode" = "include" ]; then
                    add_multiport_rules "$family" "$table" "$net" "0x$pmark" "$pports" "$name_chain"
                elif [ "$pmode" = "exclude" ]; then
                    add_multiport_rules "$family" "$table" "$net" "0x$pmark" "$pports" "RETURN"
                    set -- -m connmark --mark 0x"$pmark" -m conntrack ! --ctstate INVALID -p "$net" $comment -j "$name_chain"
                    ipt -A PREROUTING "$@" >/dev/null 2>&1
                fi
            done <<USER_POLICIES_EOF
$user_policies
USER_POLICIES_EOF

            # Политика xkeen (стандартная)
            if [ -n "$policy_mark" ]; then
                # заданы порты проксирования
                if [ -n "$port_donor" ]; then
                    add_multiport_rules "$family" "$table" "$net" "$policy_mark" "$port_donor" "$name_chain"
                # заданы порты исключения
                elif [ -n "$port_exclude" ]; then
                    add_multiport_rules "$family" "$table" "$net" "$policy_mark" "$port_exclude" "RETURN"
                    set -- -m connmark --mark "$policy_mark" -m conntrack ! --ctstate INVALID -p "$net" $comment -j "$name_chain"
                    ipt -A PREROUTING "$@" >/dev/null 2>&1
                else
                    # Политика xkeen, когда порты не указаны (проксирование на всех портах)
                    set -- -m connmark --mark "$policy_mark" -m conntrack ! --ctstate INVALID $all_ports_proto_match $comment -j "$name_chain"
                    ipt -A PREROUTING "$@" >/dev/null 2>&1
                fi
            # НЕТ политики xkeen
            else
                # заданы порты проксирования
                if [ -n "$port_donor" ]; then
                    add_multiport_rules "$family" "$table" "$net" "" "$port_donor" "$name_chain"
                # заданы порты исключения
                elif [ -n "$port_exclude" ]; then
                    add_multiport_rules "$family" "$table" "$net" "" "$port_exclude" "RETURN"
                    set -- -m conntrack ! --ctstate INVALID -p "$net" $comment -j "$name_chain"
                    ipt -A PREROUTING "$@" >/dev/null 2>&1
                # Если нет ни xkeen, ни пользовательских политик -> перехватываем всё
                else
                    set -- -m conntrack ! --ctstate INVALID $all_ports_proto_match $comment -j "$name_chain"
                    ipt -A PREROUTING "$@" >/dev/null 2>&1
                fi
            fi
        done
    }

    # Добавление цепочек для проксирования трафика Entware
    add_output() {
        family="$1"
        table="$2"

        [ "$proxy_router" != "on" ] && return

        out_chain="${name_chain}_out"

        # ":${name_chain}_out -" в blob создаст/flush'ит chain атомарно,
        # body заполняется всегда.
        orig_chain="$chain"
        chain="$out_chain"

        # Разрешаем traceroute 
        ipt -A "$out_chain" -p udp --dport 33434:33534 $comment -j RETURN >/dev/null 2>&1

        ipt -A "$out_chain" -o lo $comment -j RETURN >/dev/null 2>&1
        ipt -A "$out_chain" -m mark --mark 255 $comment -j RETURN >/dev/null 2>&1
        policy_bypass_marks="$policy_mark $policy_mark_full"

        if [ -n "$bypass_policies" ]; then
            user_policy_marks=$(printf '%s\n' "$bypass_policies" | awk -F'|' '$2 != "" {print "0x"$2}')
            policy_bypass_marks="$policy_bypass_marks $user_policy_marks"
        fi

        for bypass_mark in $policy_bypass_marks; do
            [ -n "$bypass_mark" ] && ipt -A "$out_chain" -m mark --mark "$bypass_mark" $comment -j RETURN >/dev/null 2>&1
        done

        for nfqws_bypass_mark in $nfqws_mark; do
            [ -n "$nfqws_bypass_mark" ] || continue
            case "$nfqws_bypass_mark" in
                */*) ;;
                *) nfqws_bypass_mark="$nfqws_bypass_mark/$nfqws_bypass_mark" ;;
            esac
            ipt -A "$out_chain" -m mark --mark "$nfqws_bypass_mark" $comment -j RETURN >/dev/null 2>&1
        done

        add_exclude_rules "$out_chain"

        add_ipset_exclude ext_exclude hash:ip
        add_ipset_exclude wan_exclude hash:ip
        add_ipset_exclude user_exclude hash:net
        add_geo_exclude

        chain="$orig_chain"

        for net in $networks; do
            if [ "$mode_proxy" = "Hybrid" ]; then
                [ "$table" = "nat"    ] && [ "$net" != "tcp" ] && continue
                [ "$table" = "mangle" ] && [ "$net" != "udp" ] && continue
            fi

            proto_match="-p $net"

            if [ -n "$port_donor" ]; then
                # В xkeen_out попадают только порты проксирования
                add_multiport_rules "$family" "$table" "$net" "" "$port_donor" "$out_chain" OUTPUT
            else
                set -- -m conntrack ! --ctstate INVALID $proto_match $comment -j "$out_chain"
                ipt -A OUTPUT "$@" >/dev/null 2>&1
                # Порты исключения: RETURN до итогового MARK/REDIRECT
                add_multiport_rules "$family" "$table" "$net" "" "$port_exclude" "RETURN" "$out_chain"
            fi

            if [ "$table" = "$table_redirect" ]; then
                set -- -p "$net" $comment -j REDIRECT --to-port "$port_redirect"
                ipt -A "$out_chain" "$@" >/dev/null 2>&1
            elif [ "$table" = "$table_tproxy" ]; then
                set -- -p "$net" $comment -j MARK --set-mark "$table_mark"
                ipt -A "$out_chain" "$@" >/dev/null 2>&1
            fi
        done
    }

    dns_redir() {
        family="$1"
        table="nat"

        [ "$aghfix" != "on" ] && return
        [ "$file_dns" = "true" ] && [ "$proxy_dns" = "on" ] && return

        all_marks=""
        [ -n "$policy_mark" ] && all_marks="$policy_mark"
        [ -n "$policy_mark_full" ] && all_marks="$policy_mark_full $all_marks"
        [ -n "$custom_mark" ] && all_marks="$custom_mark $all_marks"

        if [ -n "$user_policies" ]; then
            user_marks=$(echo "$user_policies" | awk -F'|' '{if ($2 != "") print "0x"$2}')
            all_marks="$all_marks $user_marks"
        fi
        all_marks=$(printf '%s\n' $all_marks | awk 'NF && !seen[$0]++' | tr '\n' ' ')

        if [ -n "$renew_clients" ] && [ "$family" = "iptables" ]; then
            all_marks="$all_marks 0x584b004c 0x584b0044"
            if [ -n "${renew_policy_direct:-}" ]; then
                _rpd_marks=$(printf '%s\n' "$renew_policy_direct" | awk 'NF>=3 && $3 != "" {print $3}')
                all_marks="$all_marks $_rpd_marks"
            fi
        fi

        all_marks=$(printf '%s\n' $all_marks | awk 'NF && !seen[$0]++')

        for mark in $all_marks; do
            mark=$(echo "$mark" | tr -d ' \r\n')
            [ -z "$mark" ] && continue

            for proto in udp tcp; do
                set -- -p "$proto" -m mark --mark "$mark" -m pkttype --pkt-type unicast -m "$proto" --dport 53 $comment -j REDIRECT --to-ports $aghport
                ipt -I _NDM_HOTSPOT_DNSREDIR "$@" >/dev/null 2>&1
            done
        done
    }

    # Лёгкий путь. NDM зовёт netfilter.d на каждую пересобранную (type, table)
    # пару, schedule.d дёргает хук ради deny-MAC ipset — в этих вызовах наши
    # правила часто уже на месте. Если все xkeen-цепочки и tagged-правила
    # уцелели, полная пересборка не нужна: только идемпотентные маршруты и
    # ре-синхронизация deny-MAC. Любое сомнение -> полная пересборка.
    _xkeen_hook_tables=""
    if [ "$mode_proxy" = "TProxy" ] || [ "$mode_proxy" = "Hybrid" ] || \
       [ "$mode_proxy_full" = "TProxy" ] || [ "$mode_proxy_full" = "Hybrid" ]; then
        _xkeen_hook_tables="$table_tproxy"
    fi
    if [ "$table_redirect" != "$table_tproxy" ] && \
       { [ "$mode_proxy" = "Redirect" ] || [ "$mode_proxy" = "Hybrid" ] || \
         [ "$mode_proxy_full" = "Redirect" ] || [ "$mode_proxy_full" = "Hybrid" ]; }; then
        _xkeen_hook_tables="$_xkeen_hook_tables $table_redirect"
    fi

    _xkeen_table_intact() {
        _ti_bin="$1"; _ti_tbl="$2"
        _ti_main=0; _ti_force=0

        # Основная политика: есть ли в этой таблице цепочка $name_chain
        case "$_ti_tbl/$mode_proxy" in
            "$table_tproxy"/TProxy|"$table_tproxy"/Hybrid|"$table_redirect"/Redirect|"$table_redirect"/Hybrid) _ti_main=1 ;;
        esac

        # xkeen_full: цепочка ${name_chain}_force создаётся, только если
        # режим подходит для таблицы И задан force-порт этой таблицы
        # (те же условия, что у вызова и раннего return в add_force_ipt_rule)
        case "$_ti_tbl/$mode_proxy_full" in
            "$table_tproxy"/TProxy|"$table_tproxy"/Hybrid)
                [ -n "$port_dscp_force_proxy_tproxy" ] && _ti_force=1 ;;
            "$table_redirect"/Redirect|"$table_redirect"/Hybrid)
                [ -n "$port_dscp_force_proxy_redirect" ] && _ti_force=1 ;;
        esac

        # A tagged RETURN (deny MAC) is not evidence of a working jump.
        local _ti_pre
        _ti_pre=$("$_ti_bin" -w -t "$_ti_tbl" -nL PREROUTING 2>/dev/null) || return 1
        if [ "$_ti_main" = 1 ]; then
            printf '%s\n' "$_ti_pre" | grep -E "^$name_chain[[:space:]].*/\\* $comment_tag " >/dev/null || return 1
            [ "$("$_ti_bin" -w -t "$_ti_tbl" -S "$name_chain" 2>/dev/null | wc -l)" -gt 1 ] || return 1
            if [ "$proxy_router" = "on" ]; then
                "$_ti_bin" -w -t "$_ti_tbl" -nL OUTPUT 2>/dev/null | grep -Eq "^${name_chain}_out[[:space:]].*/\\* $comment_tag " || return 1
            fi
        fi
        if [ "$_ti_force" = 1 ]; then
            printf '%s\n' "$_ti_pre" | grep -E "^${name_chain}_force[[:space:]].*/\\* $comment_tag " >/dev/null || return 1
            [ "$("$_ti_bin" -w -t "$_ti_tbl" -S "${name_chain}_force" 2>/dev/null | wc -l)" -gt 1 ] || return 1
        fi
        return 0
    }

    _xkeen_family_intact() {
        _bin="$1"
        for _tbl in $_xkeen_hook_tables; do
            _xkeen_table_intact "$_bin" "$_tbl" || return 1
        done
        if [ "$aghfix" = "on" ] && ! { [ "$file_dns" = "true" ] && [ "$proxy_dns" = "on" ]; }; then
            "$_bin" -w -t nat -nL _NDM_HOTSPOT_DNSREDIR 2>/dev/null | grep -Fq "/* $comment_tag */" || return 1
        fi
        return 0
    }

    # Этот fast-path сокращает только время выполнения ниже по коду —
    # к моменту вызова ash уже полностью разобрал весь if/fi выше
    # (см. комментарий у открывающего `if pidof`), включая ~700 строк
    # full-rebuild-функций, определённых раньше этой точки.
    _xkeen_rules_intact() {
        _xkeen_cache_ready || return 1
        [ -n "$_xkeen_hook_tables" ] || return 1
        if [ "$iptables_supported" = "true" ]; then
            _xkeen_family_intact iptables || return 1
        fi
        if [ "$ip6tables_supported" = "true" ]; then
            _xkeen_family_intact ip6tables || return 1
        fi
        return 0
    }

    # OOM can leave an existing geo set empty even though its list is valid.
    # Refill only the broken state, keeping ordinary renews inexpensive.
    _xkeen_refill_geo_if_empty() {
        _rg_set="$1"
        _rg_file="$2"
        _rg_family="$3"
        [ -s "$_rg_file" ] || return 0
        ipset save "$_rg_set" 2>/dev/null | awk '/^add /{ok=1} END{exit !ok}' && return 0
        _rg_entries=$(sed -e 's/\r$//' -e 's/#.*//' -e '/^[[:space:]]*$/d' "$_rg_file")
        [ -n "$_rg_entries" ] || return 0
        _rg_tmp="${_rg_set}_renew_tmp"
        ipset create "$_rg_set" hash:net family "$_rg_family" -exist 2>/dev/null || return 1
        ipset create "$_rg_tmp" hash:net family "$_rg_family" -exist 2>/dev/null || return 1
        if ipset flush "$_rg_tmp" 2>/dev/null &&
           printf '%s\n' "$_rg_entries" | awk '{print "add '"$_rg_tmp"' "$1}' | ipset restore -exist &&
           ipset save "$_rg_tmp" 2>/dev/null | awk '/^add /{ok=1} END{exit !ok}'; then
            if ! ipset swap "$_rg_set" "$_rg_tmp" 2>/dev/null; then
                ipset destroy "$_rg_tmp" 2>/dev/null
                return 1
            fi
        else
            log_router "warn" "Не удалось восстановить $_rg_set из $_rg_file"
            ipset destroy "$_rg_tmp" 2>/dev/null
            return 1
        fi
        ipset destroy "$_rg_tmp" 2>/dev/null
    }

    # Текущий WAN IPv4 (тот же способ, что get_exclude_ip4 при генерации).
    # На коротком DHCP lease (MGTS ~300 с) renew приходит каждые ~150 с
    # с тем же IP: NDM всё равно зовёт netfilter.d. Если IP не сменился
    # и цепочки на месте — не трогаем даже configure_route (он и так
    # идемпотентен, но лишние ip route show на каждом renew не нужны).
    _xkeen_wan_state="$_xkeen_rundir/wan_ip"
    _xkeen_cur_wan=$(ip -o route get 77.88.8.8 2>/dev/null | sed -n 's/.*src \([^ ]*\).*/\1/p')
    _xkeen_prev_wan=$(cat "$_xkeen_wan_state" 2>/dev/null)

    # WAN-адреса роутера -> wan_exclude / wan_exclude6 (dst -> RETURN в цепочках).
    # Наборы подключены к цепочкам и не пересоздаются при их пересборке, а адрес
    # может появиться позже старта XKeen или смениться (renew, PPPoE). add -exist
    # вызывается на каждом прогоне: если кто-то сбросил набор, адрес вернётся.
    _xkeen_sync_wan_exclude() {
        _sw_set="$1"; _sw_cur="$2"; _sw_file="$3"; _sw_fam="$4"
        [ -n "$_sw_cur" ] || return 0
        _sw_prev=""
        if [ -e "$_sw_file" ]; then
            _sw_prev=$(cat "$_sw_file") || return 1
        fi
        ipset add "$_sw_set" "$_sw_cur" -exist 2>/dev/null || {
            ipset create "$_sw_set" hash:ip family "$_sw_fam" -exist 2>/dev/null || return 1
            ipset add "$_sw_set" "$_sw_cur" -exist 2>/dev/null || return 1
        }
        [ "$_sw_cur" != "$_sw_prev" ] || return 0
        printf '%s' "$_sw_cur" > "$_sw_file.tmp.$$" || { rm -f "$_sw_file.tmp.$$"; return 1; }
        if [ -n "$_sw_prev" ] && ! ipset del "$_sw_set" "$_sw_prev" -exist 2>/dev/null; then
            rm -f "$_sw_file.tmp.$$"
            return 1
        fi
        mv -f "$_sw_file.tmp.$$" "$_sw_file" || { rm -f "$_sw_file.tmp.$$"; return 1; }
    }
    # wan_ip — признак успешного прогона: без него следующее событие NDM
    # не пойдёт по быстрому пути и повторит настройку.
    _xkeen_save_wan_state() {
        if [ "$_nf_rc" -ne 0 ]; then
            rm -f "$_xkeen_wan_state"
        elif [ -n "$_xkeen_cur_wan" ]; then
            printf '%s' "$_xkeen_cur_wan" > "$_xkeen_wan_state"
        fi
    }

    _nf_rc=0
    if command -v ipset >/dev/null 2>&1; then
        if [ "$iptables_supported" = "true" ]; then
            _xkeen_sync_wan_exclude wan_exclude "$_xkeen_cur_wan" "$_xkeen_rundir/wan_ext4" inet || _nf_rc=1
        fi
        if [ "$ip6tables_supported" = "true" ]; then
            _xkeen_cur_wan6=$(ip -o -6 route get 2a02:6b8::feed:0ff 2>/dev/null | sed -n 's/.*src \([^ ]*\).*/\1/p')
            _xkeen_sync_wan_exclude wan_exclude6 "$_xkeen_cur_wan6" "$_xkeen_rundir/wan_ext6" inet6 || _nf_rc=1
        fi
    fi

    # Кэш готовых restore-блобов. При включённом strict_killswitch в ключ
    # входят также текущие default/kernel маршруты, чтобы смена топологии
    # (например, LAN -> WAN) сразу инвалидировала устаревшие Local-правила.
    _xkeen_cache_dir="$_xkeen_rundir/rules_cache"

    _xkeen_cache_key() {
        if [ -n "$renew_clients" ]; then
            { cat "$0"; ip -4 route show table all default 2>/dev/null; ip -4 route show table main 2>/dev/null; } | md5sum 2>/dev/null | awk '{print $1}'
        else
            md5sum "$0" 2>/dev/null | awk '{print $1}'
        fi
    }

    _xkeen_cache_valid() {
        [ -s "$_xkeen_cache_dir/key" ] || return 1
        [ "$(cat "$_xkeen_cache_dir/key" 2>/dev/null)" = "$(_xkeen_cache_key)" ]
    }

    # Reuse the result only under this hook's lock and with no dynamic route key.
    _xkeen_static_cache=""
    if [ -z "$renew_clients" ]; then
        if _xkeen_cache_valid; then _xkeen_static_cache=yes; else _xkeen_static_cache=no; fi
    fi
    _xkeen_cache_ready() {
        case "$_xkeen_static_cache" in yes) return 0 ;; no) return 1 ;; esac
        _xkeen_cache_valid
    }

    if [ -n "$_xkeen_cur_wan" ] && [ "$_xkeen_cur_wan" = "$_xkeen_prev_wan" ] && _xkeen_rules_intact; then
        # IP тот же, цепочки целы: deny-MAC обновляется и для schedule.d —
        # здесь curl под lock только мешает соседним событиям NDM.
        if [ "$iptables_supported" = "true" ]; then _xkeen_refill_geo_if_empty geo_exclude "$ru_exclude_ipv4" inet || _nf_rc=1; fi
        if [ "$ip6tables_supported" = "true" ]; then _xkeen_refill_geo_if_empty geo_exclude6 "$ru_exclude_ipv6" inet6 || _nf_rc=1; fi
        _xkeen_save_wan_state
        _xkeen_release_nf_lock
        _xkeen_sync_deny_mac_ipset || _nf_rc=1
        exit "$_nf_rc"
    fi

    if _xkeen_rules_intact; then
        if [ "$iptables_supported" = "true" ]; then configure_route 4 || _nf_rc=1; fi
        if [ "$ip6tables_supported" = "true" ]; then configure_route 6 || _nf_rc=1; fi
        if [ "$iptables_supported" = "true" ]; then _xkeen_refill_geo_if_empty geo_exclude "$ru_exclude_ipv4" inet || _nf_rc=1; fi
        if [ "$ip6tables_supported" = "true" ]; then _xkeen_refill_geo_if_empty geo_exclude6 "$ru_exclude_ipv6" inet6 || _nf_rc=1; fi
        _xkeen_save_wan_state
        _xkeen_release_nf_lock
        _xkeen_sync_deny_mac_ipset || _nf_rc=1
        exit "$_nf_rc"
    fi

    _xkeen_ensure_ipsets() {
        command -v ipset >/dev/null 2>&1 || return 0
        if [ "$iptables_supported" = "true" ]; then
            ipset list -n ext_exclude >/dev/null 2>&1 || ipset create ext_exclude hash:ip family inet -exist 2>/dev/null
            ipset list -n wan_exclude >/dev/null 2>&1 || ipset create wan_exclude hash:ip family inet -exist 2>/dev/null
            ipset list -n user_exclude >/dev/null 2>&1 || ipset create user_exclude hash:net family inet -exist 2>/dev/null
            ipset list -n geo_exclude >/dev/null 2>&1 || ipset create geo_exclude hash:net family inet -exist 2>/dev/null
            ipset list -n geo_override >/dev/null 2>&1 || ipset create geo_override hash:net family inet -exist 2>/dev/null
        fi
        if [ "$ip6tables_supported" = "true" ]; then
            ipset list -n ext_exclude6 >/dev/null 2>&1 || ipset create ext_exclude6 hash:ip family inet6 -exist 2>/dev/null
            ipset list -n wan_exclude6 >/dev/null 2>&1 || ipset create wan_exclude6 hash:ip family inet6 -exist 2>/dev/null
            ipset list -n user_exclude6 >/dev/null 2>&1 || ipset create user_exclude6 hash:net family inet6 -exist 2>/dev/null
            ipset list -n geo_exclude6 >/dev/null 2>&1 || ipset create geo_exclude6 hash:net family inet6 -exist 2>/dev/null
            ipset list -n geo_override6 >/dev/null 2>&1 || ipset create geo_override6 hash:net family inet6 -exist 2>/dev/null
        fi
    }

    # Восстанавливает хвостовой перевод строки, съеденный $(cat ...):
    # _xkeen_apply_table печатает блоб через printf '%s' и рассчитывает,
    # что каждая строка правил завершена.
    _xkeen_cache_load() {
        for _cn in v4_nat v4_mangle v6_nat v6_mangle; do
            _cb=$(cat "$_xkeen_cache_dir/$_cn" 2>/dev/null)
            [ -n "$_cb" ] || continue
            case "$_cn" in
                v4_nat) _xkeen_v4_nat_rules="$_cb
" ;;
                v4_mangle) _xkeen_v4_mangle_rules="$_cb
" ;;
                v6_nat) _xkeen_v6_nat_rules="$_cb
" ;;
                v6_mangle) _xkeen_v6_mangle_rules="$_cb
" ;;
            esac
        done
    }

    _xkeen_cache_save() {
        rm -rf "${_xkeen_cache_dir}.new" 2>/dev/null
        mkdir -p "${_xkeen_cache_dir}.new" 2>/dev/null || return 0
        printf '%s' "$_xkeen_v4_nat_rules"    > "${_xkeen_cache_dir}.new/v4_nat"
        printf '%s' "$_xkeen_v4_mangle_rules" > "${_xkeen_cache_dir}.new/v4_mangle"
        printf '%s' "$_xkeen_v6_nat_rules"    > "${_xkeen_cache_dir}.new/v6_nat"
        printf '%s' "$_xkeen_v6_mangle_rules" > "${_xkeen_cache_dir}.new/v6_mangle"
        _xkeen_cache_key > "${_xkeen_cache_dir}.new/key"
        rm -rf "${_xkeen_cache_dir}.old" 2>/dev/null
        [ -d "$_xkeen_cache_dir" ] && mv "$_xkeen_cache_dir" "${_xkeen_cache_dir}.old" 2>/dev/null
        if mv "${_xkeen_cache_dir}.new" "$_xkeen_cache_dir" 2>/dev/null; then
            rm -rf "${_xkeen_cache_dir}.old" 2>/dev/null
        else
            [ -d "${_xkeen_cache_dir}.old" ] && mv "${_xkeen_cache_dir}.old" "$_xkeen_cache_dir" 2>/dev/null
        fi
    }

    if _xkeen_cache_ready; then
        _xkeen_ensure_ipsets
        if [ "$iptables_supported" = "true" ]; then _xkeen_refill_geo_if_empty geo_exclude "$ru_exclude_ipv4" inet || _nf_rc=1; fi
        if [ "$ip6tables_supported" = "true" ]; then _xkeen_refill_geo_if_empty geo_exclude6 "$ru_exclude_ipv6" inet6 || _nf_rc=1; fi
        _xkeen_cache_load
        if [ "$iptables_supported" = "true" ]; then configure_route 4 || _nf_rc=1; fi
        if [ "$ip6tables_supported" = "true" ]; then configure_route 6 || _nf_rc=1; fi
        if ! _xkeen_apply; then
            rm -f "$_xkeen_wan_state"
            _xkeen_release_nf_lock
            _xkeen_flush_udp_conntrack
            _xkeen_sync_deny_mac_ipset || :
            exit 1
        fi
        _xkeen_save_wan_state
        _xkeen_release_nf_lock
        _xkeen_flush_udp_conntrack
        _xkeen_sync_deny_mac_ipset || _nf_rc=1
        exit "$_nf_rc"
    fi

    if [ -n "$port_donor" ] || [ -n "$port_exclude" ]; then
        [ "$file_dns" = "true" ] && [ "$proxy_dns" = "on" ] && [ -n "$port_donor" ] && port_donor="$port_dns,$port_donor"
    fi

    # Наборы ipset, уже созданные в этом прогоне (см. add_ipset_exclude /
    # add_geo_exclude): повторный `ipset create -exist` пропускается.
    _xk_sets_done=""

    for family in iptables ip6tables; do

        [ "$family" = "ip6tables" ] && [ "$ip6tables_supported" != "true" ] && continue
        [ "$family" = "iptables" ] && [ "$iptables_supported" != "true" ] && continue

        if [ "$family" = "ip6tables" ]; then
            exclude_list="$val_exclude_ip6_static"
            local_exclude_list="$val_exclude_ip6_local"
            proxy_ip="$ipv6_proxy"
            configure_route 6 || _nf_rc=1
        else
            exclude_list="$val_exclude_ip4"
            local_exclude_list=""
            proxy_ip="$ipv4_proxy"
            configure_route 4 || _nf_rc=1
        fi
        for table in "$table_tproxy" "$table_redirect"; do
            case "$table/$mode_proxy" in
                mangle/TProxy|mangle/Hybrid|nat/Redirect|nat/Hybrid)
                    add_ipt_rule "$family" "$table" "$name_chain"
                    add_output "$family" "$table"
                    ;;
            esac
            case "$table/$mode_proxy_full" in
                mangle/TProxy|mangle/Hybrid|nat/Redirect|nat/Hybrid)
                    add_force_ipt_rule "$family" "$table" "${name_chain}_force"
                    ;;
            esac
            if { [ "$table" = "$table_redirect" ] && { [ "$mode_proxy" = "Redirect" ] || [ "$mode_proxy" = "Hybrid" ] || [ "$mode_proxy_full" = "Redirect" ] || [ "$mode_proxy_full" = "Hybrid" ]; }; } ||
               { [ "$table" = "$table_tproxy" ] && { [ "$mode_proxy" = "TProxy" ] || [ "$mode_proxy" = "Hybrid" ] || [ "$mode_proxy_full" = "TProxy" ] || [ "$mode_proxy_full" = "Hybrid" ]; }; }; then
                add_prerouting "$family" "$table"
            fi
        done

        dns_redir "$family"
    done

    if ! _renew_classify; then
        log_router "err" "Cannot generate strict_killswitch Direct rules"
        _xkeen_release_nf_lock
        exit 1
    fi
    # Атомарно применяем все аккумулированные правила одним
    # iptables-restore --noflush per (family, table).
    if ! _xkeen_apply; then
        rm -f "$_xkeen_wan_state"
        _xkeen_release_nf_lock
        _xkeen_flush_udp_conntrack
        _xkeen_sync_deny_mac_ipset
        exit 1
    fi

    # Блобы детерминированы конфигурацией — сохраняем для быстрых
    # последующих прогонов (см. _xkeen_cache_* выше).
    _xkeen_cache_save

    # Медленная часть (curl к hotspot API) — строго после восстановления
    # правил и после снятия nf-lock: см. комментарий у _xkeen_sync_deny_mac_ipset.
    _xkeen_save_wan_state
    _xkeen_release_nf_lock
    _xkeen_flush_udp_conntrack
    _xkeen_sync_deny_mac_ipset || _nf_rc=1
    exit "$_nf_rc"
else
    # mkdir-lock с PID: обычный touch-файл залипал навсегда после OOM
    # посреди respawn mihomo из хука — следующие события NDM тихо no-op.
    _xkeen_start_lock="$_xkeen_rundir/starting.lock.d"
    if ! mkdir "$_xkeen_start_lock" 2>/dev/null; then
        _sl_pid=$(cat "$_xkeen_start_lock/pid" 2>/dev/null)
        if [ -n "$_sl_pid" ] && kill -0 "$_sl_pid" 2>/dev/null; then
            exit 0
        fi
        rm -rf "$_xkeen_start_lock" 2>/dev/null
        mkdir "$_xkeen_start_lock" 2>/dev/null || exit 0
    fi
    printf '%s' "$$" > "$_xkeen_start_lock/pid"
    trap 'rm -rf "$_xkeen_start_lock"' EXIT INT TERM

    fd_limit="$other_fd"
    [ "$arm_cpu" = "true" ] && fd_limit="$arm64_fd"
    ulimit -SHn "$fd_limit"

    export SSL_CERT_FILE="$file_ca"
    case "$name_client" in
        xray)
            export XRAY_LOCATION_CONFDIR="$directory_xray_config"
            export XRAY_LOCATION_ASSET="$directory_xray_asset"
            ( _apply_core_env; exec "$name_client" run >/dev/null 2>&1 ) &
        ;;
        mihomo)
            export CLASH_HOME_DIR="$directory_configs_app"
            # Мягкий лимит памяти для Go GC. Значение запекается при
            # configure_firewall из xkeen.json (gomemlimit_percent /
            # gomemlimit_mb) или внешнего GOMEMLIMIT.
            if [ -z "$GOMEMLIMIT" ] && [ -n "$gomemlimit_value" ]; then
                export GOMEMLIMIT="$gomemlimit_value"
            fi
            ( _apply_core_env; exec "$name_client" >/dev/null 2>&1 ) &
        ;;
    esac
    _probe=0
    while [ "$_probe" -lt 60 ]; do
        proxy_status && break
        _probe=$((_probe + 1))
        usleep 100000
    done
    unset _probe
    rm -rf "$_xkeen_start_lock"
    trap - EXIT INT TERM
    if proxy_status; then
        restart_script "$@"
    else
        exit 1
    fi
fi
EOL
    sed -i '1,2!{/^[[:space:]]*#/d; /^[[:space:]]*$/d}' "$file_netfilter_hook"
    chmod 700 "$file_netfilter_hook"
    # Пропускаем перезапись, если итоговое содержимое не отличается от live:
    # экономим запись на flash при повторных S05xkeen start от NDM.
    if [ -f "$_hook_live" ] && [ "$(cat "$file_netfilter_hook")" = "$(cat "$_hook_live")" ]; then
        rm -f "$file_netfilter_hook"
    else
        mv -f "$file_netfilter_hook" "$_hook_live" || {
            rm -f "$file_netfilter_hook"
            file_netfilter_hook="$_hook_live"
            log_router "err" "Не удалось атомарно обновить netfilter-хук"
            return 1
        }
    fi
    file_netfilter_hook="$_hook_live"

    # Schedule.d-хук: NDM вызывает scripts/schedule.d при start/stop расписаний
    # (родительский контроль). Хук дёргает netfilter.d/proxy.sh, который
    # ре-синхронизирует ipset deny-MAC из актуального hotspot API.
    # Тот же tmp+сравнение+atomic-mv паттерн, что и у proxy.sh выше: heredoc
    # статичен, но голый exists-check "застынет" на старом содержимом после
    # апгрейда XKeen, поэтому сравниваем содержимое, а не факт наличия файла.
    if ! write_schedule_hook; then
        log_router "warn" "Не удалось обновить schedule.d-хук; синхронизация deny-MAC по событиям расписания недоступна"
    fi

    return 0
}

write_schedule_hook() {
    mkdir -p "$(dirname "$file_schedule_hook")" 2>/dev/null || return 1
    _schedule_hook_tmp="${file_schedule_hook}.tmp.$$"
    rm -f "$_schedule_hook_tmp" || return 1
    if ! cat > "$_schedule_hook_tmp" <<'SCHEDULE_EOL'
#!/bin/sh
# XKeen: re-sync deny MAC ipset on schedule start/stop. Auto-generated. DO NOT EDIT!
[ "$1" = "start" ] || [ "$1" = "stop" ] || exit 0
[ -x /opt/etc/ndm/netfilter.d/proxy.sh ] && /opt/etc/ndm/netfilter.d/proxy.sh
SCHEDULE_EOL
    then
        rm -f "$_schedule_hook_tmp"
        return 1
    fi
    if [ -f "$file_schedule_hook" ] && [ "$(cat "$_schedule_hook_tmp")" = "$(cat "$file_schedule_hook")" ]; then
        rm -f "$_schedule_hook_tmp" || return 1
        return 0
    fi
    if ! chmod 755 "$_schedule_hook_tmp" || ! mv -f "$_schedule_hook_tmp" "$file_schedule_hook"; then
        rm -f "$_schedule_hook_tmp"
        return 1
    fi
    return 0
}

# Удаление правил iptables
clean_firewall() {
    _acquire_nf_lock
    _cf_nf_rc=$?
    # Re-entrant calls from the lock owner are safe; never clean without
    # either acquiring the lock or confirming that this PID already owns it.
    [ "$_cf_nf_rc" -eq 1 ] && return 1
    _cf_failed=0
    _cf_hook_failed=0
    _cf_clean_failed=0
    _cf_hook_bak=""

    # Read all tables before touching the live hook. A missing xtables
    # extension can make -S print a valid prefix and then exit nonzero.
    get_ipver_support
    local _cf_v4_nat="" _cf_v4_mangle="" _cf_v6_nat="" _cf_v6_mangle=""
    local _cf_snapshot _cf_supported _cf_rc
    for family in iptables ip6tables; do
        _cf_supported="$iptables_supported"
        [ "$family" != ip6tables ] || _cf_supported="$ip6tables_supported"
        for chain in nat mangle; do
            _cf_rc=0
            _cf_snapshot=$("$family" -w -t "$chain" -S 2>&1) || _cf_rc=$?
            if [ "$_cf_rc" -ne 0 ]; then
                case "$_cf_snapshot" in
                    *"Table does not exist"*) continue ;;
                    *ndmmark*)
                        if _cf_snapshot=$(_xkeen_tagged_snapshot "$family" "$chain"); then
                            _cf_rc=0
                        else
                            _cf_snapshot="ndmmark fallback failed"
                        fi ;;
                    *"-A "*|*"-N "*|*"-P "*) ;;
                    *) [ "$_cf_supported" = true ] || continue ;;
                esac
            fi
            if [ "$_cf_rc" -ne 0 ] || [ -z "$_cf_snapshot" ]; then
                # Inactive families can lack the binary/table entirely.
                [ "$_cf_supported" != true ] && [ -z "$_cf_snapshot" ] && continue
                log_router "err" "clean_firewall: $family -t $chain -S failed (rc=$_cf_rc)"
                if [ "${1:-}" = best_effort ]; then
                    _cf_failed=1
                    continue
                fi
                [ "$_cf_nf_rc" -eq 2 ] || _release_nf_lock
                return 1
            fi
            case "$family:$chain" in
                iptables:nat) _cf_v4_nat="$_cf_snapshot" ;;
                iptables:mangle) _cf_v4_mangle="$_cf_snapshot" ;;
                ip6tables:nat) _cf_v6_nat="$_cf_snapshot" ;;
                ip6tables:mangle) _cf_v6_mangle="$_cf_snapshot" ;;
            esac
        done
    done

    # Атомарно гасим хук, предварительно сохранив резервную копию вне netfilter.d
    # (с правами 600, чтобы NDM не мог её запустить) на случай отказа clean_run.
    if [ -f "$file_netfilter_hook" ] || [ -e "$file_netfilter_hook" ]; then
        if [ -s "$file_netfilter_hook" ]; then
            _cf_hook_bak="$xkeen_rundir/proxy.sh.bak.$$"
            if ! cp "$file_netfilter_hook" "$_cf_hook_bak" 2>/dev/null || ! chmod 600 "$_cf_hook_bak" 2>/dev/null; then
                rm -f "$_cf_hook_bak" 2>/dev/null
                log_router "err" "Не удалось сохранить резервную копию netfilter-хука перед очисткой"
                if [ "$_cf_nf_rc" -ne 2 ]; then
                    _release_nf_lock || :
                fi
                return 1
            fi
        fi
        _cf_hook_tmp="${file_netfilter_hook}.clean.$$"
        if ! : > "$_cf_hook_tmp"; then
            _cf_hook_failed=1
        elif ! mv -f "$_cf_hook_tmp" "$file_netfilter_hook" 2>/dev/null; then
            : > "$file_netfilter_hook" || _cf_hook_failed=1
            rm -f "$_cf_hook_tmp" 2>/dev/null
        fi
    fi


    # Раньше на каждую пару (семейство, таблица) выполнялось ~7 запусков
    # iptables (2x -S, 5x -nL) и по конвейеру grep|cat|sed на каждый -S.
    # Теперь таблица читается ОДНИМ вызовом -S; наличие цепочек определяется
    # в shell по строкам "-N <цепочка>" без единого форка. Порядок и набор
    # операций -D/-F/-X не изменились.
    _cr_chain_exists() {
        case "$_cr_dump_nl" in
            *"
-N $1
"*) return 0 ;;
        esac
        return 1
    }

    _cr_flush_del() {
        _cr_chain_exists "$1" || return 0
        "$family" -w -t "$table" -F "$1" >/dev/null 2>&1 || return 1
        "$family" -w -t "$table" -X "$1" >/dev/null 2>&1 || return 1
    }

    clean_run() {
        local _cr_failed=0
        family="$1"
        table="$2"
        name_chain="$3"

        local _cr_dump="$4" _cr_dump_nl
        [ -n "$_cr_dump" ] || return 0
        _cr_dump_nl="
$_cr_dump
"

        # Use the same validated snapshot for hotspot redirects.
        _cr_rules=$(printf '%s\n' "$_cr_dump" | grep -E -- '^-A (PREROUTING|OUTPUT|_NDM_HOTSPOT_DNSREDIR) ' | sed 's/--comment "\([^" ]*\)"/--comment \1/g' | grep -E -- "$comment_tag( |$)" \
            | { if [ "$keep_killswitch" = "on" ]; then grep -v -- "-j ${name_chain}_killswitch"; else cat; fi; } \
            | sed 's/^-A /-D /')
        while IFS= read -r rule; do
            [ -n "$rule" ] || continue
            # Intentional word splitting: iptables -S emits argv fields.
            "$family" -w -t "$table" $rule >/dev/null 2>&1 || _cr_failed=1
        done <<EOF
$_cr_rules
EOF

        _cr_flush_del "$name_chain" || _cr_failed=1
        out_chain="${name_chain}_out"
        _cr_flush_del "$out_chain" || _cr_failed=1
        force_chain="${name_chain}_force"
        _cr_flush_del "$force_chain" || _cr_failed=1
        divert_chain="${name_chain}_divert"
        _cr_flush_del "$divert_chain" || _cr_failed=1
        killswitch_chain="${name_chain}_killswitch"
        [ "$keep_killswitch" != "on" ] && _cr_flush_del "$killswitch_chain" || {
            [ "$keep_killswitch" = "on" ] || _cr_failed=1
        }
        return "$_cr_failed"
    }

    clean_run iptables nat "$name_chain" "$_cf_v4_nat" || _cf_clean_failed=1
    clean_run iptables mangle "$name_chain" "$_cf_v4_mangle" || _cf_clean_failed=1
    clean_run ip6tables nat "$name_chain" "$_cf_v6_nat" || _cf_clean_failed=1
    clean_run ip6tables mangle "$name_chain" "$_cf_v6_mangle" || _cf_clean_failed=1

    # Если очистка таблиц не удалась, прокси остаётся работать: возвращаем
    # резервную копию хука, освобождаем lock и при живом ядре восстанавливаем
    # правила через _apply_startup_hook (снимает ks.hold на время запуска и
    # возвращает маркер при неудаче).
    if [ "$_cf_clean_failed" -ne 0 ] && [ "${1:-}" = best_effort ]; then
        _cf_failed=1
    elif [ "$_cf_clean_failed" -ne 0 ]; then
        if [ -n "$_cf_hook_bak" ] && [ -f "$_cf_hook_bak" ]; then
            if cp "$_cf_hook_bak" "$file_netfilter_hook" 2>/dev/null; then
                chmod 700 "$file_netfilter_hook" 2>/dev/null || :
            fi
            rm -f "$_cf_hook_bak" 2>/dev/null
        fi
        if [ "$_cf_nf_rc" -ne 2 ]; then
            _release_nf_lock || :
        fi
        if [ -s "$file_netfilter_hook" ] && proxy_status; then
            _apply_startup_hook >/dev/null 2>&1 ||
                log_router "err" "Не удалось восстановить правила после неудачной очистки"
        fi
        return 1
    fi
    [ -n "$_cf_hook_bak" ] && rm -f "$_cf_hook_bak" 2>/dev/null
    [ "$_cf_hook_failed" -ne 0 ] && _cf_failed=1

    # Kill-switch сносится вместе с прокси-правилами (stop, ветка «не-proxy»,
    # emergency_clear): снимаем state-файл хука, чтобы netfilter-хук снова
    # мог применять прокси-набор. При hold (keep_killswitch="on", путь
    # restart) цепочка сохраняется — и файл остаётся на месте.
    if [ "$keep_killswitch" != "on" ]; then
        rm -f "$xkeen_rundir/ks.hold"
    fi

    if command -v ip >/dev/null 2>&1; then
        for family in 4 6; do
            while ip -"$family" rule del fwmark "$table_mark" lookup "$table_id" >/dev/null 2>&1; do :; done
            if ip -"$family" route show table "$table_id" 2>/dev/null | grep -q .; then
                ip -"$family" route flush table "$table_id" >/dev/null 2>&1 || _cf_failed=1
            fi
        done
    fi

    # Очистка и удаление списков ipset
    if command -v ipset >/dev/null 2>&1; then
        # Один "ipset list -n" вместо flush+destroy для каждого набора;
        # если list -n не поддерживается — прежний цикл по всем наборам.
        _cf_list_ok=0
        if _cf_sets=$(ipset list -n 2>/dev/null); then
            _cf_list_ok=1
            _cf_sets="
$_cf_sets
"
        else
            _cf_sets=""
        fi
        for set in geo_override geo_override6 geo_exclude geo_exclude6 user_exclude user_exclude6 wan_exclude wan_exclude6 "$name_ipset_deny_mac"; do
            if [ "${_cf_keep_geo:-0}" = "1" ]; then
                case "$set" in
                    geo_exclude|geo_exclude6) continue ;;
                esac
            fi
            if [ "${_cf_keep_geo:-0}" != "1" ]; then
                rm -f "$xkeen_rundir/geo_exclude.stamp" "$xkeen_rundir/geo_exclude6.stamp"
            fi
            if [ "$_cf_list_ok" -eq 1 ]; then
                case "$_cf_sets" in
                    *"
$set
"*) ;;
                    *) continue ;;
                esac
            else
                # Some older ipset builds lack `list -n`; check each target
                # before treating a missing set as a cleanup failure.
                ipset list "$set" >/dev/null 2>&1 || continue
            fi
            if ! ipset flush "$set" >/dev/null 2>&1; then
                _cf_failed=1
            else
                # Внешний netfilter-хук (например пользовательский фильтр) может держать refcount на ipset.
                # Когда правила самого XKeen уже сняты и proxy.sh обнулён, отказ destroy не должен срывать stop/restart.
                ipset destroy "$set" >/dev/null 2>&1 || true
            fi
        done
    fi

    # Schedule.d-hook идемпотентно перегенерируется в configure_firewall,
    # на остановке убираем чтобы NDM не дёргал мёртвый netfilter.d/proxy.sh.
    [ -f "$file_schedule_hook" ] && rm -f "$file_schedule_hook" || {
        [ -f "$file_schedule_hook" ] || [ ! -e "$file_schedule_hook" ] || _cf_failed=1
    }

    # rc=2 — re-entrant (тот же PID уже держал lock), чужой замок не снимаем.
    if [ "$_cf_nf_rc" -ne 2 ]; then
        _release_nf_lock || _cf_failed=1
        [ ! -e "$xkeen_rundir/netfilter.lock.d" ] || _cf_failed=1
    fi
    return "$_cf_failed"
}

# Мониторинг файловых дескрипторов
proxy_process_pids() {
    local _proxy_pid _proc_root
    _proc_root="${xkeen_proc_root:-/proc}"
    if [ "$1" != "xray" ]; then
        pidof "$1"
        return
    fi
    # pidof может вернуть короткоживущий `xray api` или config-test раньше
    # основного демона. Используем тот же argv-фильтр, что и proxy_pids().
    for _proxy_pid in $(pidof "$1"); do
        if tr '\000' '\n' 2>/dev/null < "$_proc_root/$_proxy_pid/cmdline" | awk '
            NR == 2 { command = $0 }
            /^--?(test|dump)(=true)?$/ { oneshot = 1 }
            END {
                running = NR == 1 || command == "run" || (command ~ /^-/ && command !~ /^--?(h|help|version)$/)
                exit !(running && !oneshot)
            }
        '; then
            printf '%s\n' "$_proxy_pid"
        fi
    done
}

monitor_fd() {
    local client_pid limit current proc_root
    proc_root="${xkeen_proc_root:-/proc}"
    while true; do
        for client_pid in $(proxy_process_pids "$name_client"); do
          if [ -n "$client_pid" ] && [ -d "$proc_root/$client_pid/fd" ]; then
            limit=$(awk '/Max open files/ {print $4}' "$proc_root/$client_pid/limits")
            case "$limit" in
                ''|*[!0-9]*) ;;
                *)
                    set -- "$proc_root/$client_pid"/fd/*
                    [ -e "$1" ] || set --
                    current=$#
                    if [ "$limit" -gt 0 ] && [ "$current" -gt $((limit * 90 / 100)) ]; then
                        log_router "warn" "Ядро $core_title открыло $current из $limit файловых дескрипторов, инициирован перезапуск"
                        rm -f "$file_pid_fd"
                        fd_out=true
                        proxy_stop && proxy_start "on"
                        exit 0
                    fi
                    ;;
            esac
          fi
        done
        sleep "$delay_fd"
    done
}

load_ipset() {
    # $1 - набор, $2 - файл, $3 - семейство
    # Без файла только гарантируем наличие набора, содержимое не трогаем
    [ -f "$2" ] || { ipset list -n "$1" >/dev/null 2>&1 || ipset create "$1" hash:net family "$3" -exist; return; }

    if [ "$3" = "inet6" ]; then
        addr_regex='([0-9a-fA-F]{0,4}:){1,7}[0-9a-fA-F]{0,4}(/[0-9]{1,3})?'
    else
        addr_regex='([0-9]{1,3}\.){3}[0-9]{1,3}(/[0-9]{1,2})?'
    fi

    # GeoIPSET не должен заменяться пустым набором. Пустые пользовательские
    # списки обрабатываются отдельно. Проверка нужна только при cache miss.
    sed 's/#.*//' "$2" | grep -Eq "$addr_regex" || return 1
    # Загрузка одним `ipset restore`
    load_user_ipset_family "$1" "$3" "$addr_regex" "$2"
}

cleanup_fd_monitor() {
    [ -f "$file_pid_fd" ] || return 0
    kill "$(cat "$file_pid_fd")" 2>/dev/null
    rm -f "$file_pid_fd"
}

missing_files_template='
  '"${light_blue}"'Отсутствуют исполняемые файлы:'"${reset}"'
  '"${yellow}"'%b'"${reset}"'

  '"${green}"'Возможные причины:'"${reset}"'
  • XKeen установлен во внутреннюю память и на ней недостаточно места
  • У файла отсутствуют права на выполнение

  '"${green}"'Рекомендуемые действия:'"${reset}"'
  • Переустановите XKeen на внешний накопитель
  • Скопируйте недостающий файл вручную и сделайте исполняемым
'

check_binary() {
    local file path check_cmd
    file="$1"
    path="$install_dir/$file"

    if [ ! -f "$path" ] || [ ! -x "$path" ]; then
        return 1
    fi

    check_cmd="version"
    [ "$file" = "xray" ] && check_cmd="version"
    [ "$file" = "yq" ] && check_cmd="--version"
    [ "$file" = "mihomo" ] && check_cmd="-v"

    if ! "$path" "$check_cmd" >/dev/null 2>&1; then
        log_router "err" "Бинарный файл $file аварийно остановлен"
        log_error_terminal "
  Бинарный файл ${yellow}$file${reset} аварийно остановлен
  ${red}Файл повреждён или несовместим с процессором${reset} вашего роутера
  Установите другую версию ${yellow}$file${reset}
"
        return 1
    fi

    return 0
}

info_health_binary() {
    missing_files=""

    add_to_missing() {
        file_name="$1"
        prefix="  - " 
        
        if [ -z "$missing_files" ]; then
            missing_files="${prefix}${yellow}${file_name}${reset}"
        else
            missing_files="${missing_files}\n  ${prefix}${yellow}${file_name}${reset}"
        fi
    }

    case "$name_client" in
        xray)
            if ! check_binary xray; then add_to_missing "xray"; fi
            ;;
       mihomo)
            for file in mihomo yq; do
                if ! check_binary "$file"; then add_to_missing "$file"; fi
            done
            ;;
        esac

    if [ -n "$missing_files" ]; then
        log_error_terminal "$(printf "$missing_files_template" "$missing_files")"
    fi
}

_release_coldstart_guard() {
    _gpid=$(cat "$xkeen_rundir/coldstart.lock.d/pid" 2>/dev/null)
    if [ "$_gpid" = "$$" ]; then
        _lock_drop "$xkeen_rundir/coldstart.lock.d" "$$" || return 0
    elif [ -d "$xkeen_rundir/coldstart.lock.d" ]; then
        # Владелец мёртв (например, после emergency_clear, где $$ — это hook,
        # а не cold_start): замок протух, чистим, а не оставляем до следующего
        # _acquire. Живого чужого владельца не трогаем, в том числе того, кто
        # занял guard уже после чтения pid: _lock_reap сверяет его под замком.
        if [ -n "$_gpid" ] && kill -0 "$_gpid" 2>/dev/null; then
            return 0
        fi
        _lock_reap "$xkeen_rundir/coldstart.lock.d" "$_gpid" || return 0
    fi
    rm -f "$xkeen_rundir/coldstart.lock"
    return 0
}

# Встроенный read открывает /proc/self/stat в текущем shell, включая
# фоновые subshell, где $$ по-прежнему содержит PID родительского shell.
_xkeen_read_self_pid() {
    local _stat_rest
    IFS=' ' read -r _self_pid _stat_rest 2>/dev/null < /proc/self/stat || return 1
    case "$_self_pid" in ''|0|*[!0-9]*) return 1 ;; esac
}

# Защита от параллельного входа в proxy_start/proxy_stop из двух
# триггеров (cold_start vs xkeen -restart, два S05xkeen start
# подряд от NDM и т.п.). Второй конкурент тихо выходит.
# rc=0  — захватили; rc=1 — реальный конкурент; rc=2 — re-entrant
# (тот же процесс уже владеет mutex'ом, например proxy_start вложенно
# вызывает proxy_stop при TProxy 443-конфликте — не релизим).
_acquire_proxy_mutex() {
    local _self_pid
    _xkeen_read_self_pid || return 1
    if mkdir "$xkeen_rundir/proxy.mutex.d" 2>/dev/null; then
        printf '%s\n' "$_self_pid" > "$xkeen_rundir/proxy.mutex.d/pid" || { rm -rf "$xkeen_rundir/proxy.mutex.d"; return 1; }
        return 0
    fi
    _mpid=$(cat "$xkeen_rundir/proxy.mutex.d/pid" 2>/dev/null)
    if [ "$_mpid" = "$_self_pid" ]; then
        return 2
    fi
    if [ -z "$_mpid" ]; then
        usleep 100000 2>/dev/null || sleep 1
        _mpid=$(cat "$xkeen_rundir/proxy.mutex.d/pid" 2>/dev/null)
        if [ "$_mpid" = "$_self_pid" ]; then
            return 2
        fi
    fi
    if [ -n "$_mpid" ] && kill -0 "$_mpid" 2>/dev/null; then
        return 1
    fi
    # Реcheck перед rm -rf: между чтением протухшего pid выше и этой строкой
    # другой процесс мог успеть сделать свой mkdir+printf — не сносим чужой
    # свежий lock.
    _lock_reap "$xkeen_rundir/proxy.mutex.d" "$_mpid" || return 1
    mkdir "$xkeen_rundir/proxy.mutex.d" 2>/dev/null || return 1
    printf '%s\n' "$_self_pid" > "$xkeen_rundir/proxy.mutex.d/pid" || { rm -rf "$xkeen_rundir/proxy.mutex.d"; return 1; }
    return 0
}

_release_proxy_mutex() {
    if [ -n "${_deny_pid:-}" ]; then
        wait "$_deny_pid" 2>/dev/null || :
        _deny_pid=""
    fi
    local _self_pid
    _xkeen_read_self_pid && _lock_drop "$xkeen_rundir/proxy.mutex.d" "$_self_pid"
}

# Тот же mkdir-lock, что у netfilter-хука. Нужен stop/emergency_clear,
# чтобы не сносить цепочки посреди iptables-restore на DHCP renew.
_acquire_nf_lock() {
    local _self_pid
    _xkeen_read_self_pid || return 1
    _xkeen_nf_lock="$xkeen_rundir/netfilter.lock.d"
    _lock_try=0
    while [ "$_lock_try" -lt 50 ]; do
        if mkdir "$_xkeen_nf_lock" 2>/dev/null; then
            _xkeen_lock_owned=1
            printf '%s\n' "$_self_pid" > "$_xkeen_nf_lock/pid" || { rm -rf "$_xkeen_nf_lock"; _xkeen_lock_owned=''; return 1; }
            return 0
        fi
        _lock_pid=$(cat "$_xkeen_nf_lock/pid" 2>/dev/null)
        if [ "$_lock_pid" = "$_self_pid" ]; then
            return 2
        fi
        if [ -n "$_lock_pid" ] && ! kill -0 "$_lock_pid" 2>/dev/null; then
            _lock_reap "$_xkeen_nf_lock" "$_lock_pid" && continue
        elif [ -z "$_lock_pid" ]; then
            _lock_reap "$_xkeen_nf_lock" "" && continue
        fi
        _lock_try=$((_lock_try + 1))
        usleep 100000 2>/dev/null || sleep 1
    done
    # The PID may still own the lock while applying netfilter rules. Never
    # remove an unverified/live lock after timeout; callers must leave state
    # untouched and report the busy lock.
    return 1
}

_release_nf_lock() {
    if [ "$_xkeen_lock_owned" = "1" ]; then
        local _self_pid
        _xkeen_read_self_pid && _lock_drop "$xkeen_rundir/netfilter.lock.d" "$_self_pid" || return 1
        _xkeen_lock_owned=""
    fi
}

# Install an explicit fail-closed policy only after an unintentional core
# failure.  Only traffic already selected by xkeen policy marks is dropped;
# LAN/management and all unmarked traffic remain untouched.  The restore blob
# is atomic and uses the same netfilter lock as normal cleanup.
enable_killswitch() {
    [ "$killswitch" = "on" ] || return 0
    _ks_marks="$policy_mark $policy_mark_full"
    if [ -n "$user_policies" ]; then
        _ks_user_marks=$(printf '%s\n' "$user_policies" | awk -F'|' '$2 != "" && $3 != "none" {print "0x"$2}')
        _ks_marks="$_ks_marks $_ks_user_marks"
    fi
    _ks_marks=$(printf '%s\n' $_ks_marks | awk '!seen[$0]++' | tr '\n' ' ')
    _ks_valid=""
    _ks_badmark=0
    for _ks_mark in $_ks_marks; do
        case "$_ks_mark" in
            0[xX]) _ks_bad=1 ;;
            0[xX]*[!0-9A-Fa-f]*) _ks_bad=1 ;;
            0[xX]*) _ks_bad=0 ;;
            *[!0-9]*) _ks_bad=1 ;;
            *) _ks_bad=0 ;;
        esac
        if [ "$_ks_bad" -eq 1 ]; then
            log_router "err" "Kill-switch: некорректный mark '$_ks_mark' — пропущен"
            _ks_badmark=1
        else
            _ks_valid="$_ks_valid $_ks_mark"
        fi
    done
    _ks_marks=$_ks_valid
    [ -n "$(printf '%s' "$_ks_marks" | tr -d ' ')" ] || {
        log_router "warn" "Kill-switch не установлен: нет policy-mark для безопасной выборки трафика"
        return 1
    }

    _acquire_nf_lock
    _ks_lock_rc=$?
    [ "$_ks_lock_rc" -eq 1 ] && return 1
    _ks_failed=$_ks_badmark
    _ks_installed=0
    for _ks_family in iptables ip6tables; do
        if [ "$_ks_family" = "iptables" ] && [ "$iptables_supported" != "true" ]; then continue; fi
        if [ "$_ks_family" = "ip6tables" ] && [ "$ip6tables_supported" != "true" ]; then continue; fi
        _ks_restore="${_ks_family}-restore"
        _ks_has_jump=0
        _ks_pre=$("$_ks_family" -w -t mangle -nL PREROUTING 2>/dev/null) || {
            log_router "err" "Cannot verify Kill-switch in $_ks_family PREROUTING"
            _ks_failed=1
            _ks_pre=""
        }
        printf '%s\n' "$_ks_pre" | grep -Eq "^${name_chain}_killswitch[[:space:]]" && _ks_has_jump=1
        if [ "$_ks_family" = "iptables" ]; then
            _ks_local="10.0.0.0/8 172.16.0.0/12 192.168.0.0/16"
        else
            _ks_local="fc00::/7 fe80::/10"
        fi
        _ks_blob=$( {
            printf '*mangle\n'
            printf ':%s_killswitch -\n' "$name_chain"
            # доступ к роутеру/LAN не блокируем
            for _ks_net in $_ks_local; do
                printf '%s\n' "-A ${name_chain}_killswitch -d $_ks_net $comment -j RETURN"
            done
            for _ks_mark in $_ks_marks; do
                [ -n "$_ks_mark" ] || continue
                printf '%s\n' "-A ${name_chain}_killswitch -m mark --mark ${_ks_mark} $comment -j DROP"
            done
            [ "$_ks_has_jump" -eq 1 ] || printf '%s\n' "-A PREROUTING $comment -j ${name_chain}_killswitch"
            printf 'COMMIT\n'
        } )
        _ks_err=$(printf '%s\n' "$_ks_blob" | "$_ks_restore" --noflush 2>&1) || {
            _ks_failed=1
            log_router "err" "Kill-switch не установлен ($_ks_restore): $(printf '%s' "$_ks_err" | head -n1)"
            echo "$_ks_err" >&2
            continue
        }
        _ks_installed=1
    done
    # State-файл ДО снятия nf-lock: иначе окно между release и записью
    # файла позволяет хуку применить прокси-набор и снести свежий jump.
    # При частичной неудаче файл остаётся (fail-closed), хук заблокирован,
    # снимется следующим clean_firewall/disable_killswitch.
    _ks_hold_tmp="$xkeen_rundir/ks.hold.$$"
    if [ "$_ks_installed" -ne 1 ] || [ -d "$xkeen_rundir/ks.hold" ] || ! printf '%s\n' hold > "$_ks_hold_tmp" || ! mv -f "$_ks_hold_tmp" "$xkeen_rundir/ks.hold"; then
        rm -f "$_ks_hold_tmp" 2>/dev/null
        log_router "err" "Kill-switch: no active rules or cannot persist ks.hold"
        _ks_failed=1
    fi
    [ "$_ks_lock_rc" -eq 2 ] || _release_nf_lock
    [ "$_ks_failed" -eq 0 ] || return 1
    if [ "$1" = "hold" ]; then
        log_router "notice" "Kill-switch блокирует трафик политик XKeen на время перезапуска"
    else
        log_router "warn" "Kill-switch включён: трафик политик XKeen заблокирован до явного stop/start"
    fi
}

# Применяет пользовательские переменные окружения для ядра из xkeen.json
# (xkeen.core.env). Вызывается внутри subshell перед exec ядра, не трогая
# окружение самого S05xkeen и отфильтровывая опасные/системные имена.
_apply_core_env() {
    if [ "${_xkeen_json_cache_set:-0}" = 1 ]; then
        case "$_xkeen_json_cache" in *env*|*"\u"*) ;; *) return 0 ;; esac
    fi
    [ -f "$xkeen_config" ] || return 0
    local _ce_lines _ce_line _ce_k _ce_v
    _ce_lines=$(_xkeen_cached_json | jq -sr '
        if length == 1 then .[0] else {} end |
        if type == "object" and (.xkeen | type == "object") and (.xkeen.core | type == "object") and (.xkeen.core.env | type == "object") then
            .xkeen.core.env | to_entries[] |
            select(.value | type == "string" or type == "number" or type == "boolean") |
            (.value | tostring) as $v |
            select([.key, $v] | all(.[]; explode | all(.[]; . != 0))) |
            select((($v | contains("\n")) or ($v | contains("\r")) or (.key | contains("\n")) or (.key | contains("\r")) or (.key | contains("="))) | not) |
            "\(.key)=\($v)"
        else empty end
    ' 2>/dev/null) || return 0
    [ -n "$_ce_lines" ] || return 0
    while IFS= read -r _ce_line; do
        [ -n "$_ce_line" ] || continue
        _ce_k=${_ce_line%%=*}
        _ce_v=${_ce_line#*=}
        case "$_ce_k" in
            ''|[0-9]*|*[!A-Za-z0-9_]*) continue ;;
            name_client|PATH|LD_*|IFS|ENV|BASH_ENV|HOME|SHELL|SSL_CERT_FILE|CLASH_HOME_DIR|XRAY_LOCATION_CONFDIR|XRAY_LOCATION_ASSET)
                continue ;;
        esac
        export "$_ce_k=$_ce_v"
    done <<EOF
$_ce_lines
EOF
}

_ks_load_marks_from_hook() {
    [ -f "$file_netfilter_hook" ] || return 1
    policy_mark=$(sed -n "s/^policy_mark='\(.*\)'\$/\1/p" "$file_netfilter_hook" | head -n1)
    policy_mark_full=$(sed -n "s/^policy_mark_full='\(.*\)'\$/\1/p" "$file_netfilter_hook" | head -n1)
    user_policies=$(awk '
        !inblk && /^user_policies=\047/ { inblk = 1; sub(/^user_policies=\047/, "") }
        inblk {
            line = $0; closing = 0
            if (line ~ /\047$/) { sub(/\047$/, "", line); closing = 1 }
            if (line != "") print line
            if (closing) exit
        }' "$file_netfilter_hook")
    return 0
}

disable_killswitch() {
    _acquire_nf_lock
    _dk_rc=$?
    [ "$_dk_rc" -eq 1 ] && return 1
    local _dk_failed=0 _dk_rules _dk_chain="${name_chain}_killswitch"
    for _dk_family in iptables ip6tables; do
        if [ "$_dk_family" = "iptables" ] && [ "$iptables_supported" != "true" ]; then continue; fi
        if [ "$_dk_family" = "ip6tables" ] && [ "$ip6tables_supported" != "true" ]; then continue; fi
        _dk_table=$("$_dk_family" -w -t mangle -nL 2>/dev/null) || {
            _dk_failed=1
            log_router "err" "Не удалось прочитать mangle в $_dk_family"
            continue
        }
        printf '%s\n' "$_dk_table" | grep -q "^Chain ${_dk_chain} " || continue

        while "$_dk_family" -w -t mangle -D PREROUTING $comment -j "$_dk_chain" >/dev/null 2>&1; do :; done
        _dk_rules=$("$_dk_family" -w -t mangle -nL PREROUTING 2>/dev/null) || {
            _dk_failed=1
            log_router "err" "Не удалось проверить jump Kill-switch в $_dk_family"
            continue
        }
        if printf '%s\n' "$_dk_rules" | grep -Eq "^${_dk_chain}[[:space:]]"; then
            _dk_failed=1
            log_router "err" "Не удалось удалить jump Kill-switch в $_dk_family"
            continue
        fi

        if ! "$_dk_family" -w -t mangle -F "$_dk_chain" >/dev/null 2>&1; then
            _dk_failed=1
            log_router "err" "Не удалось очистить цепочку $_dk_chain в $_dk_family"
            continue
        fi
        if ! "$_dk_family" -w -t mangle -X "$_dk_chain" >/dev/null 2>&1; then
            _dk_failed=1
            log_router "err" "Не удалось удалить цепочку $_dk_chain в $_dk_family"
            continue
        fi
        if "$_dk_family" -w -t mangle -nL "$_dk_chain" >/dev/null 2>&1; then
            _dk_failed=1
            log_router "err" "Цепочка $_dk_chain всё ещё существует в $_dk_family"
        fi
    done
    [ "$_dk_rc" -eq 2 ] || _release_nf_lock || _dk_failed=1
    [ "$_dk_failed" -eq 0 ] && rm -f "$xkeen_rundir/ks.hold"
    return "$_dk_failed"
}

# Аварийная очистка при сбое ядра. Порядок важен: СНАЧАЛА ставим и проверяем
# DROP (hold), потом снимаем TPROXY-правила с сохранением цепочки kill-switch.
# Прежний порядок clean_firewall -> enable_killswitch открывал окно ~1 с без защиты
# (новые потоки уходили напрямую в WAN и дальше жили в FASTNAT).
# keep_killswitch на время очистки принудительно "on", после - прежнее значение:
# restart-хвост по нему решает, печатать ли «Kill-switch остаётся включённым».
emergency_clear() {
    local retries=0 retries_max=50
    [ "${1:-}" != watchdog ] || retries_max=600
    while :; do
        _acquire_proxy_mutex
        _ec_mutex_rc=$?
        [ "$_ec_mutex_rc" -eq 1 ] || break
        if [ "${1:-}" = watchdog ] && { [ ! -f "$xkeen_rundir/ready" ] || proxy_status; }; then
            return 2
        fi
        if [ "$retries" -ge "$retries_max" ]; then
            log_router "err" "Аварийная очистка не выполнена: proxy.mutex занят. Выполните xkeen -stop"
            return 3
        fi
        retries=$((retries + 1))
        usleep 100000 2>/dev/null || sleep 1
    done
    # Пока watchdog ждал, пользователь мог выполнить stop или заменить ядро.
    if [ "${1:-}" = watchdog ] && { [ ! -f "$xkeen_rundir/ready" ] || proxy_status; }; then
        [ "$_ec_mutex_rc" -ne 0 ] || _release_proxy_mutex
        return 2
    fi
    rm -f "$xkeen_rundir/ready"
    _release_coldstart_guard
    cleanup_fd_monitor
    local _ec_failed=0
    _ec_prev_keep="$keep_killswitch"
    _ec_hold=0
    if [ "$killswitch" = "on" ]; then
        # clean_firewall обнуляет хук, из которого берутся метки, - читаем до него.
        [ -n "$policy_mark$policy_mark_full$user_policies" ] || _ks_load_marks_from_hook
        enable_killswitch hold && _ec_hold=1
    fi
    if [ "$_ec_hold" -eq 1 ]; then
        keep_killswitch="on"
        clean_firewall best_effort || _ec_failed=1
        keep_killswitch="$_ec_prev_keep"
    elif [ "$killswitch" = "on" ]; then
        # Частичная неудача hold (например, не записался ks.hold или одно семейство):
        # не сносим уже поставленный DROP до повторной попытки.
        keep_killswitch="on"
        clean_firewall best_effort || _ec_failed=1
        keep_killswitch="$_ec_prev_keep"
        enable_killswitch && _ec_hold=1
    else
        clean_firewall best_effort || _ec_failed=1
        enable_killswitch
    fi
    if [ "$_ec_hold" -eq 1 ]; then _run_user_hook on_killswitch emergency; fi
    if [ "$_ec_mutex_rc" -eq 0 ]; then
        _release_proxy_mutex
    fi
    return "$_ec_failed"
}

# Применение перехвата после подтверждения ядра и снятие Kill-switch.
# Общая для штатного пути (сразу после старта) и для hold-пути restart
# (после подтверждения, что ядро живо).
# Хук под ks.hold выходит no-op'ом, поэтому маркер снимается перед прямым
# запуском. Jump kill-switch delete-list не трогает: хук снимает его сам и только
# после успеха всех таблиц.
# rc 0 - перехват применён (в т.ч. если снятие Kill-switch подтвердить не удалось,
# об этом выводится предупреждение); rc 1 - правила применены не полностью:
# ready сохраняется, чтобы NDM повторил применение, Kill-switch не снимается.
_geo_header() {
    ipset list "$1" -t 2>/dev/null | awk -F': ' '
        /^Size in memory:/ { size=$2 }
        /^Number of entries:/ { count=$2 }
        END {
            if (size ~ /^[0-9]+$/ && count ~ /^[0-9]+$/) print size ":" count
            else if (size ~ /^[0-9]+$/) print size
        }'
}

_load_geo_cached() {
    local source header cached cache="$xkeen_rundir/$1.stamp"
    source=$(stat -t "$2" 2>/dev/null || :)
    header=$(_geo_header "$1") || header=""
    cached=$(cat "$cache" 2>/dev/null || :)
    if [ -n "$source" ] && [ -n "$header" ] && [ "$cached" = "$source|$header" ]; then
        return 0
    fi
    rm -f "$cache" || return 1
    load_ipset "$@" || return 1
    header=$(_geo_header "$1") || header=""
    if [ -n "$source" ] && [ -n "$header" ] &&
       [ "$(stat -t "$2" 2>/dev/null || :)" = "$source" ]; then
        printf '%s|%s\n' "$source" "$header" > "$cache"
    fi
}

_apply_startup_hook() {
    local synced=0 hold=0
    if [ -n "${_deny_pid:-}" ]; then
        wait "$_deny_pid" && synced=1
        _deny_pid=""
    fi
    [ ! -f "$xkeen_rundir/ks.hold" ] || hold=1
    rm -f "$xkeen_rundir/ks.hold" || return 1
    if _XKEEN_DENY_MAC_SYNCED="$synced" sh "$file_netfilter_hook"; then
        return 0
    fi
    [ "$hold" -eq 0 ] || printf '%s\n' hold > "$xkeen_rundir/ks.hold"
    return 1
}

_activate_proxy_rules() {
    _activate_rc=0
    if [ "$mode_proxy" != "Other" ] && ! _apply_startup_hook; then
        _activate_rc=1
        log_warning_terminal "Не удалось применить netfilter-хук"
    elif [ -n "${_deny_pid:-}" ]; then
        wait "$_deny_pid" 2>/dev/null || :
        _deny_pid=""
    fi
    if [ "$iptables_supported" = "true" ] && [ -f "$ru_exclude_ipv4" ]; then
        _load_geo_cached geo_exclude "$ru_exclude_ipv4" inet || _activate_rc=1
    fi
    if [ "$ip6tables_supported" = "true" ] && [ -f "$ru_exclude_ipv6" ]; then
        _load_geo_cached geo_exclude6 "$ru_exclude_ipv6" inet6 || _activate_rc=1
    fi
    load_user_ipset
    if [ "$_activate_rc" -ne 0 ]; then
        echo -e "  ${yellow}XKeen${reset} запущен, но правила применены ${red}не полностью${reset}; повтор произойдёт по следующему событию netfilter" >&2
        return 1
    fi
    keep_killswitch="off"
    if disable_killswitch; then
        echo -e "  ${yellow}XKeen${reset} ${green}запущен${reset} в режиме ${light_blue}${mode_proxy}${reset} на ядре ${yellow}$core_title${reset}"
    else
        echo -e "  ${yellow}XKeen${reset} запущен, но не удалось подтвердить отключение Kill-switch; часть трафика может оставаться заблокированной" >&2
    fi
    return 0
}

# Пользовательские хуки из xkeen.json (xkeen.hooks).
# Выполняются в фоне без ожидания завершения, не тормозя старт/остановку XKeen.
_run_user_hook() {
    local event="$1" path=""
    case "${_xkeen_json_cache:-}" in *hooks*|*"\u"*) ;; *) return 0 ;; esac
    [ -f "$xkeen_config" ] || return 0
    path=$(_xkeen_cached_json | jq -r --arg ev "$event" '
        if type == "object" and (.xkeen | type == "object") and (.xkeen.hooks | type == "object") then
            .xkeen.hooks[$ev] | if type == "string" and (explode | all(.[]; . >= 32 and . != 127)) then . else "" end
        else "" end
    ' 2>/dev/null) || return 0
    case "$path" in
        "") return 0 ;;
        /*) ;;
        *)
            log_router "warn" "Хук $event пропущен (нужен абсолютный путь): $path"
            return 0
            ;;
    esac
    if [ -L "$path" ] || [ ! -f "$path" ] || [ ! -x "$path" ]; then
        log_router "warn" "Хук $event пропущен (не исполняемый файл или symlink): $path"
        return 0
    fi
    local part="$path"
    case "/$path/" in
        */../*|*/./*)
            log_router "warn" "Хук $event пропущен (недопустимые сегменты пути): $path"
            return 0
            ;;
    esac
    while [ -n "$part" ]; do
        if [ -L "$part" ] || ! ls -ldn "$part" 2>/dev/null | awk '
            $3 == 0 && (substr($1,6,1) != "w" && substr($1,9,1) != "w" ||
                         (substr($1,1,1) == "d" && substr($1,10,1) ~ /[tT]/)) {ok=1}
            END {exit !ok}'; then
            log_router "warn" "Хук $event пропущен: небезопасные права пути"
            return 0
        fi
        part=${part%/*}
    done
    (
        XKEEN_EVENT="$event" XKEEN_REASON="${2:-}" XKEEN_CORE="$name_client" \
            XKEEN_MODE="${mode_proxy:-}" "$path" "$event" </dev/null >/dev/null 2>&1 &
    )
    return 0
}

# Запуск прокси-клиента
# Optional IPv4 guard independent of NDM's netfilter generation.
# Local delivery (including REDIRECT) and XKeen's TProxy rule must win.
_renew_clients() {
    if [ "${_xkeen_json_cache_set:-0}" = 1 ]; then
        case "$_xkeen_json_cache" in *strict_killswitch*|*"\u"*) ;; *) return 0 ;; esac
    fi
    _xkeen_cached_json | jq -r '
        def digit: . >= 48 and . <= 57;
        def ipv4: type == "string" and
            (split(".") | length == 4 and all(.[];
                length > 0 and length <= 3 and (explode | all(.[]; digit))
                and (length == 1 or .[0:1] != "0") and tonumber < 256)
                and (.[0]|tonumber) > 0 and (.[0]|tonumber) < 224 and .[0] != "127");
        .xkeen.strict_killswitch |
        if . == null or .enabled == false then empty
        elif .enabled == true and (.interface | type == "string" and length > 0 and length <= 15
            and (explode | all(.[]; digit or (. >= 65 and . <= 90) or (. >= 97 and . <= 122) or . == 95 or . == 46 or . == 45)))
            and (.protected_clients | type == "array" and length > 0 and length <= 64 and all(.[]; ipv4))
        then .interface as $dev | (.protected_clients | unique[]) + " " + $dev
        else error("invalid xkeen.strict_killswitch") end'
}

_renew_rules() {
    local rules
    rules=$(ip -4 rule show) || return 1
    printf '%s\n' "$rules" | awk '{$1=$1;print}'
}

_renew_sync() {
    local state="$xkeen_rundir/renew.clients" old="" wanted="" rules src dev entry
    local prior="" rt="" direct="$xkeen_rundir/renew.direct" records="" lan
    local pmap="" pidx=0 up_name up_mark up_mode up_ports up_rt up_tok
    local desired_direct="" target_rt target_tok
    renew_clients=""
    renew_policy_direct=""
    [ ! -f "$direct" ] || prior=$(cat "$direct") || return 1
    if [ -f "$state" ]; then old=$(cat "$state") || return 1; fi
    if [ "$1" = start ] && [ -f "$xkeen_config" ]; then
        wanted=$(_renew_clients) || return 1
    fi
    [ -n "$wanted$old$prior" ] || return 0
    rules=$(_renew_rules) || return 1
    if [ -n "$wanted" ]; then
        rt=main
        if [ -n "${policy_mark:-}" ]; then
            rt=$(printf '%s\n' "$rules" | awk -v mark="$policy_mark" '
                $2=="from" && $3=="all" && $4=="fwmark" && tolower($5)==tolower(mark) && $6=="lookup" && $7~/^[0-9]+$/ {print $7; exit}')
            [ -n "$rt" ] || return 1
        fi
        # Map each additional policy to its own Direct token and routing table.
        if [ -n "${user_policies:-}" ]; then
            while IFS='|' read -r up_name up_mark up_mode up_ports; do
                [ -n "$up_mark" ] || continue
                pidx=$((pidx + 1))
                [ "$pidx" -le 255 ] || break
                up_rt=$(printf '%s\n' "$rules" | awk -v mark="0x$up_mark" '
                    $2=="from" && $3=="all" && $4=="fwmark" && tolower($5)==tolower(mark) && $6=="lookup" && $7~/^[0-9]+$/ {print $7; exit}')
                [ -n "$up_rt" ] || continue
                up_tok=$(printf '0x584b44%02x' "$pidx")
                pmap="${pmap}${up_mark} ${up_rt} ${up_tok}
"
            done <<EOF
$user_policies
EOF
        fi
        # Reject competing routes ahead of the barrier. A newly generated
        # fwmark rule gets a lower numeric preference from the kernel.
        printf '%s\n' "$rules" | awk -v mark="$table_mark" -v tbl="$table_id" '
            $0=="0: from all lookup local" { local_ok=1; next }
            $1+0>1149 { next }
            $0==$1" from all fwmark "mark" lookup "tbl && !blocked { next }
            $1=="1147:" && $4=="fwmark" && $5=="0x584b004c" && $6=="iif" && $8=="lookup" { next }
            $1=="1148:" && $4=="fwmark" && ($5=="0x584b0044" || $5 ~ /^0x584b44[0-9a-f][0-9a-f]$/) && $6=="iif" && $8=="lookup" { next }
            $1=="1149:" && $4=="iif" && $6=="blackhole" { blocked=1; next }
            { bad=1 }
            END { exit (!local_ok || bad) }' || return 1
        while read -r src dev; do
            ip link show dev "$dev" >/dev/null 2>&1 || return 1
            entry="1149: from $src iif $dev blackhole"
            if printf '%s\n' "$rules" | grep -Fxq "$entry"; then
                printf '%s\n' "$old" | grep -Fxq "$src $dev" || return 1
                continue
            fi
            ip -4 rule add pref 1149 from "$src" iif "$dev" blackhole || return 1
            if ! printf '%s\n' "$old" | grep -Fxq "$src $dev" &&
               ! printf '%s %s\n' "$src" "$dev" >> "$state"; then
                ip -4 rule del pref 1149 from "$src" iif "$dev" blackhole
                return 1
            fi
        done <<EOF
$wanted
EOF
        while read -r src dev; do
            [ -n "$src" ] || continue
            desired_direct="${desired_direct}${src} ${dev} ${rt} 0x584b0044
"
            while read -r up_mark up_rt up_tok; do
                [ -n "$up_tok" ] || continue
                desired_direct="${desired_direct}${src} ${dev} ${up_rt} ${up_tok}
"
            done <<EOF
$pmap
EOF
        done <<EOF
$wanted
EOF
    fi
    # A missing Direct lookup falls through to the source blackhole.
    while read -r src dev entry target_tok; do
        [ -n "$src" ] || continue
        [ -n "$target_tok" ] || target_tok="0x584b0044"
        if [ -n "$desired_direct" ] && printf '%s' "$desired_direct" | grep -Fxq "$src $dev $entry $target_tok"; then
            continue
        fi
        printf '%s\n' "$rules" | grep -Fxq "1148: from $src fwmark $target_tok iif $dev lookup $entry" || continue
        ip -4 rule del pref 1148 from "$src" iif "$dev" fwmark "$target_tok" lookup "$entry" || return 1
    done <<EOF
$prior
EOF
    while read -r src dev target_rt target_tok; do
        [ -n "$src" ] || continue
        entry="1148: from $src fwmark $target_tok iif $dev lookup $target_rt"
        if printf '%s\n' "$rules" | grep -Fxq "$entry"; then
            printf '%s\n' "$prior" | grep -Fxq "$src $dev $target_rt $target_tok" || return 1
        else
            ip -4 rule add pref 1148 from "$src" iif "$dev" fwmark "$target_tok" lookup "$target_rt" || return 1
            if ! printf '%s %s %s %s\n' "$src" "$dev" "$target_rt" "$target_tok" >> "$direct"; then
                ip -4 rule del pref 1148 from "$src" iif "$dev" fwmark "$target_tok" lookup "$target_rt"
                return 1
            fi
        fi
        records="${records}${src} ${dev} ${target_rt} ${target_tok}
"
    done <<EOF
$desired_direct
EOF
    while read -r src dev; do
        [ -n "$src" ] || continue
        lan="1147: from $src fwmark 0x584b004c iif $dev lookup main suppress_prefixlength 0"
        if printf '%s\n' "$rules" | grep -Fxq "$lan"; then
            printf '%s\n' "$old" | grep -Fxq "$src $dev" || return 1
        else
            ip -4 rule add pref 1147 from "$src" iif "$dev" fwmark 0x584b004c lookup main suppress_prefixlength 0 || return 1
        fi
    done <<EOF
$wanted
EOF
    if [ -n "$records" ]; then
        printf '%s' "$records" > "$direct.new" && mv -f "$direct.new" "$direct" || return 1
    else
        rm -f "$direct" || return 1
    fi
    renew_clients="$wanted"
    renew_policy_direct="$pmap"
    # Install first. Never remove the old guard on a failed addition.
    while read -r src dev; do
        [ -n "$src" ] || continue
        printf '%s\n' "$wanted" | grep -Fxq "$src $dev" && continue
        lan="1147: from $src fwmark 0x584b004c iif $dev lookup main suppress_prefixlength 0"
        if printf '%s\n' "$rules" | grep -Fxq "$lan"; then
            ip -4 rule del pref 1147 from "$src" iif "$dev" fwmark 0x584b004c lookup main suppress_prefixlength 0 || return 1
        fi
        printf '%s\n' "$rules" | grep -Fxq "1149: from $src iif $dev blackhole" || continue
        ip -4 rule del pref 1149 from "$src" iif "$dev" blackhole || return 1
    done <<EOF
$old
EOF
    if [ -n "$wanted" ]; then
        printf '%s\n' "$wanted" > "$state.new" && mv -f "$state.new" "$state"
    else
        rm -f "$state"
    fi
}

proxy_start() {
    _acquire_proxy_mutex
    _ps_mutex_rc=$?
    if [ "$_ps_mutex_rc" -eq 1 ]; then
        _ps_wait=0
        while [ "$_ps_wait" -lt 5 ]; do
            sleep 1
            _acquire_proxy_mutex
            _ps_mutex_rc=$?
            [ "$_ps_mutex_rc" -ne 1 ] && break
            _ps_wait=$((_ps_wait + 1))
        done
        if [ "$_ps_mutex_rc" -eq 1 ]; then
            log_warning_terminal "Запуск занят другим процессом, повторите команду"
            return 1
        fi
    fi
    if [ "$_ps_mutex_rc" -eq 0 ]; then
        trap '[ -n "${_deny_pid:-}" ] && wait "$_deny_pid" 2>/dev/null || :; _deny_pid=""; _release_proxy_mutex; trap - INT TERM HUP EXIT' INT TERM HUP EXIT
    fi
    start_manual="$1"
    if [ "$start_manual" = "on" ] || [ "$start_auto" = "on" ]; then
        _invalidate_inbounds_cache
        _invalidate_mihomo_config_cache
        apply_ipv6_state
        get_ipver_support
        info_health_binary
        validate_xkeen_json
        report_policy_name_warnings
        check_policy_name_conflict
        check_xray_backups
        api_cache_init
        policy_mark=$(get_policy_mark "$name_policy")
        policy_mark_cache="$xkeen_cfg/.last_policy_mark"
        if [ -n "$policy_mark" ]; then
            _pm_tmp="${policy_mark_cache}.tmp.$$"
            (umask 077; printf '%s\n' "$policy_mark" > "$_pm_tmp") &&
                chmod 600 "$_pm_tmp" && mv -f "$_pm_tmp" "$policy_mark_cache"
        elif should_reset_policy_mark "$name_policy"; then
            # RCI ответил корректно, но политики xkeen в ответе нет:
            # её удалили вручную. Кеш недействителен, режим "для всех клиентов".
            if [ -e "$policy_mark_cache" ]; then
                rm -f "$policy_mark_cache"
                log_router "notice" "Политика $name_policy отсутствует в RCI; кеш mark сброшен, прокси будет запущен для всех клиентов"
            fi
        elif [ -s "$policy_mark_cache" ]; then
            _cached_mark=$(cat "$policy_mark_cache" 2>/dev/null)
            case "$_cached_mark" in
                0x[0-9A-Fa-f]*) policy_mark="$_cached_mark"; log_router "warn" "RCI не вернул mark xkeen; используется последний успешный mark" ;;
            esac
        else
            log_router "warn" "RCI не вернул mark xkeen; без policy-mark будет применён явный режим проксирования всех"
        fi
        policy_mark_full=$(get_policy_mark "$name_policy_full")
        user_policies=$(resolve_user_policies)
        user_policies=$(printf '%s' "$user_policies" | tr -d '\r')
        if ! _renew_sync start; then
            log_error_terminal "Не удалось настроить strict_killswitch: проверьте интерфейс, адреса и приоритеты ip rule"
            return 1
        fi
        # Метки ВСЕХ найденных политик (в т.ч. PBR-only) нужны хуку для bypass
        # в xkeen_out независимо от того, будет ли user_policies обнулён ниже
        # (политика xkeen не найдена -> перехват клиентов кастомных политик
        # отключается, но исходящий трафик ядра по-прежнему нельзя заворачивать).
        bypass_policies="$user_policies"
        validate_entware_proxy_mark
        validate_pbr_routing_mark
        log_clean
        if command -v ipset >/dev/null 2>&1; then
            ipset create "$name_ipset_deny_mac" hash:mac -exist 2>/dev/null || :
            sync_deny_mac_ipset >/dev/null 2>&1 &
            _deny_pid=$!
        fi
        process_user_ports
        process_mark_var custom_mark
        process_mark_var nfqws_mark
        detect_architecture
        port_redirect=$(get_port_redirect)
        network_redirect=$(get_network_redirect)
        port_tproxy=$(get_port_tproxy)
        network_tproxy=$(get_network_tproxy)
        mode_proxy=$(get_mode_proxy)
        if [ "$mode_proxy" != "Other" ]; then

            if [ -n "$policy_mark" ]; then
                if [ -n "$user_policies" ]; then
                    print_policy_info "yes" "yes"
                else
                    print_policy_info "yes" "no"
                fi
            else
                raw_user_policies=$(get_user_policies)
                ignored_custom="no"

                if [ -n "$raw_user_policies" ]; then
                    ignored_custom="yes"
                fi

                print_policy_info "no" "no" "$ignored_custom"

                user_policies=""
            fi

            networks=$(printf '%s\n' $network_redirect $network_tproxy | tr ',' ' ' | tr -s ' ' '\n' | sort -u | tr '\n' ' ')
            networks=${networks% }

            if [ -n "$policy_mark" ] && [ -z "$port_donor" ]; then
                port_exclude=$(get_port_exclude)
            fi
            if { [ -n "$dscp_force_proxy" ] || [ -n "$policy_mark_full" ]; } || { ! proxy_status && [ "$mode_proxy" != "Other" ]; }; then
                get_modules
            fi
            configure_dscp_force_proxy
            [ "$_modules_prepared" = "1" ] && check_tproxy_modules
            if [ "$mode_proxy" = "TProxy" ] || [ "$mode_proxy_full" = "TProxy" ]; then
                get_keenetic_port >/dev/null || {
                    proxy_stop
                    log_router "err" "Порт 443 занят сервисами Keenetic. Запуск в режиме TProxy невозможен"
                    log_error_terminal "
  Необходимый для режима ${light_blue}TProxy${reset} ${red}443 порт занят${reset} сервисами Keenetic

  Освободите его на странице 'Пользователи и доступ' веб-интерфейса роутера
"
                }
            fi
        fi
        flush_warn_gap
        if proxy_status; then
            echo -e "  ${yellow}XKeen${reset} уже ${green}запущен${reset}"
            if [ "$mode_proxy" != "Other" ] && ! configure_firewall; then
                rm -f "$xkeen_rundir/ready"
                log_warning_terminal "Не удалось записать netfilter-хук"
                _release_coldstart_guard
                _run_user_hook on_failure hook_write
                if [ "$_ps_mutex_rc" -eq 0 ]; then
                    _release_proxy_mutex
                    trap - INT TERM HUP EXIT
                fi
                return 1
            fi
            : > "$xkeen_rundir/ready"
            # ready не удаляется: следующее событие NDM повторит применение
            if [ "$mode_proxy" != "Other" ] && ! _apply_startup_hook; then
                log_warning_terminal "Не удалось применить netfilter-хук"
                _release_coldstart_guard
                _run_user_hook on_failure firewall
                if [ "$_ps_mutex_rc" -eq 0 ]; then
                    _release_proxy_mutex
                    trap - INT TERM HUP EXIT
                fi
                return 1
            fi
            if [ "$start_manual" = "on" ]; then
                log_error_terminal "Не удалось запустить ${yellow}XKeen${reset}, так как он уже запущен"
            else
                log_router "notice" "XKeen успешно запущен в режиме $mode_proxy на ядре $core_title"
                _release_coldstart_guard
            fi
        else
            log_router "notice" "Инициирован запуск XKeen"
            attempt=1

            fd_limit="$other_fd"
            [ "$arm_cpu" = "true" ] && fd_limit="$arm64_fd"
            ulimit -SHn "$fd_limit"

            export SSL_CERT_FILE="$file_ca"
            while [ "$attempt" -le "$start_attempts" ]; do
                case "$name_client" in
                    xray)
                        export XRAY_LOCATION_CONFDIR="$directory_xray_config"
                        export XRAY_LOCATION_ASSET="$directory_xray_asset"
                        find "$directory_xray_config" -maxdepth 1 -name '._*.json' -type f -delete
                        if [ -n "$fd_out" ]; then
                            ( _apply_core_env; exec nohup "$name_client" run >/dev/null 2>&1 ) &
                            unset fd_out
                        else
                            if [ "$start_verbose" = "on" ]; then
                                ( _apply_core_env; exec "$name_client" run ) &
                            else
                                ( _apply_core_env; exec "$name_client" run >/dev/null 2>&1 ) &
                            fi
                        fi
                    ;;
                    mihomo)
                        export CLASH_HOME_DIR="$directory_configs_app"
                        # См. apply_gomemlimit: доля/лимит из xkeen.json,
                        # минимум 64MiB, внешний GOMEMLIMIT не игнорируется.
                        apply_gomemlimit
                        if [ -n "$fd_out" ]; then
                            ( _apply_core_env; exec nohup "$name_client" >/dev/null 2>&1 ) &
                            unset fd_out
                        else
                            if [ "$start_verbose" = "on" ]; then
                                ( _apply_core_env; exec "$name_client" ) &
                            else
                                ( _apply_core_env; exec "$name_client" >/dev/null 2>&1 ) &
                            fi
                        fi
                        ;;
                    *) log_error_terminal "Неизвестное ядро проксирования: ${yellow}$name_client${reset}" ;;
                esac
                # Генерируем proxy.sh параллельно с инициализацией ядра
                _cf_gen_rc=0
                if [ "$mode_proxy" != "Other" ] && ! configure_firewall; then
                    _cf_gen_rc=1
                fi
                _probe_attempt=0
                while [ "$_probe_attempt" -lt 150 ]; do
                    proxy_status && break
                    _probe_attempt=$((_probe_attempt + 1))
                    usleep 20000
                done
                unset _probe_attempt
                if proxy_status; then
                    _crash_pid=$(pidof "$name_client" 2>/dev/null | awk '{print $1}')
                    if [ "$_cf_gen_rc" -ne 0 ]; then
                        rm -f "$xkeen_rundir/ready"
                        log_warning_terminal "Не удалось записать netfilter-хук"
                        _release_coldstart_guard
                        _run_user_hook on_failure hook_write
                        if [ "$_ps_mutex_rc" -eq 0 ]; then
                            _release_proxy_mutex
                            trap - INT TERM HUP EXIT
                        fi
                        return 1
                    fi
                    : > "$xkeen_rundir/ready"
                    _hook_failed=0
                    if [ "$keep_killswitch" != "on" ]; then
                        # Штатный путь: перехват применяется сразу. При ошибке
                        # запуск доводится до конца, чтобы работал watchdog.
                        _activate_proxy_rules || _hook_failed=1
                        (
                            # Даём ядру прокси время полностью инициализироваться
                            # Это защищает от ситуаций, когда xray/mihomo
                            # успевает создать PID, но затем аварийно завершается,
                            # например, из-за битой конфигурации
                            sleep 3

                            # Пустой PID (pidof не успел) не должен глушить проверку:
                            # решает итоговое !proxy_status.
                            if { [ -z "$_crash_pid" ] || ! kill -0 "$_crash_pid" 2>/dev/null; } \
                               && ! proxy_status; then
                                echo
                                echo -e "  Ядро ${yellow}$core_title${reset} ${red}аварийно завершилось${reset}"
                                echo -e "  ${green}Выполняется очистка${reset} правил прозрачного проксирования"
                                log_router "err" "Ядро $core_title аварийно завершилось после запуска"
                                emergency_clear watchdog
                                _wd_rc=$?
                                [ "$_wd_rc" -ne 2 ] || exit 0
                                if [ "$_wd_rc" -eq 3 ]; then
                                    echo -e "  ${red}Очистка не выполнена${reset}: идёт другая операция. Выполните ${yellow}xkeen -stop${reset}"
                                elif [ "$killswitch" = "on" ]; then
                                    if [ -f "$xkeen_rundir/ks.hold" ]; then
                                        echo -e "  ${red}Kill-switch активен${reset}: трафик политик XKeen заблокирован до явного ${yellow}stop${reset}/${yellow}start${reset}"
                                    else
                                        echo -e "  ${yellow}Kill-switch${reset} не удалось установить: трафик политик XKeen ${red}не заблокирован${reset}"
                                    fi
                                fi
                                _run_user_hook on_failure core_exit
                                printf '\n~ # '
                            fi
                        ) &
                    else
                        # HOLD-путь (restart): сначала подтверждаем, что ядро
                        # пережило старт, и только потом применяем перехват и
                        # снимаем Kill-switch (синхронно под mutex).
                        sleep 3
                        if ! proxy_status; then
                            echo
                            echo -e "  Ядро ${yellow}$core_title${reset} ${red}аварийно завершилось${reset}"
                            echo -e "  ${green}Выполняется очистка${reset} правил прозрачного проксирования"
                            log_router "err" "Ядро $core_title аварийно завершилось после запуска"
                            # keep_killswitch="on": цепочка и ks.hold сохраняются
                            emergency_clear
                            _run_user_hook on_failure core_exit
                            if [ "$_ps_mutex_rc" -eq 0 ]; then
                                _release_proxy_mutex
                                trap - INT TERM HUP EXIT
                            fi
                            return 1
                        fi
                        _activate_proxy_rules || _hook_failed=1
                    fi
                    if [ -n "$api_policy_json" ]; then
                        if echo "$api_policy_json" | jq --arg policy "$name_policy" -e 'any(.[]; (.description // "" | ascii_downcase) == ($policy | ascii_downcase))' > /dev/null; then
                            if [ -e "$xkeen_rundir/noinet" ]; then
                                echo
                                echo -e "  У политики ${yellow}$name_policy${reset} ${red}нет доступа в интернет${reset}"
                                echo "  Проверьте, установлена ли галка на подключении к провайдеру"
                            fi
                        fi
                    fi
                    [ "$mode_proxy" = "Other" ] && echo -e "  Функция прозрачного прокси ${red}не активна${reset}. Направляйте соединения на ${yellow}${core_title}${reset} вручную"
                    if [ "$_hook_failed" -eq 0 ]; then
                        log_router "notice" "XKeen успешно запущен в режиме $mode_proxy на ядре $core_title"
                    else
                        log_router "err" "XKeen запущен с неполными правилами в режиме $mode_proxy на ядре $core_title"
                    fi
                    _release_coldstart_guard
                    if [ "$check_fd" = "on" ]; then
                        cleanup_fd_monitor
                        monitor_fd &
                        echo $! > "$file_pid_fd"
                        log_router "notice" "Запущен контроль файловых дескрипторов ядра $core_title"
                    fi
                    if [ "$_ps_mutex_rc" -eq 0 ]; then
                        _release_proxy_mutex
                        trap - INT TERM HUP EXIT
                    fi
                    if [ "$_hook_failed" -eq 0 ]; then
                        _run_user_hook post_start
                    else
                        _run_user_hook on_failure firewall
                    fi
                    return "$_hook_failed"
                fi
                attempt=$((attempt + 1))
            done
            echo -e "  ${red}Не удалось запустить${reset} ${yellow}XKeen${reset}"
            # Порядок fail-closed: DROP — до снятия перехвата (см. emergency_clear).
            emergency_clear
            _run_user_hook on_failure start_attempts
            log_warning_terminal "Не удалось запустить ${yellow}XKeen${reset}"
            if [ "$_ps_mutex_rc" -eq 0 ]; then
                _release_proxy_mutex
                trap - INT TERM HUP EXIT
            fi
            return 1
        fi
    else
        keep_killswitch="off"
        if ! clean_firewall best_effort; then
            if [ "$_ps_mutex_rc" -eq 0 ]; then
                _release_proxy_mutex
                trap - INT TERM HUP EXIT
            fi
            return 1
        fi
    fi
    if [ "$_ps_mutex_rc" -eq 0 ]; then
        _release_proxy_mutex
        trap - INT TERM HUP EXIT
    fi
}

# Активная проба готовности окружения вместо sleep $start_delay.
# Ждём ndmc, default route и insmod-ability xt_TPROXY (deps ndm
# подгружает асинхронно уже после ndmc-ready). $start_delay сохранён
# как safety cap (FAQ #12).
_uptime_cs() {
    local seconds fraction
    IFS='. ' read -r seconds fraction _rest < /proc/uptime || return 1
    _now_cs=$((seconds * 100 + 1${fraction} - 100))
}

wait_for_ready() {
    local _deadline=0 _now_cs _left _timeout _rest
    # Срезаем ведущий ноль в $start_delay ("08"/"09")
    # иначе трактуется как восьмеричный разбор и валит арифметику
    val=${start_delay:-60}
    val=${val#"${val%%[!0]*}"}
    val=${val:-0}
    _max=$(( (val * 20 + 2) / 3 ))
    _attempt=0
    _uptime_cs && _deadline=$((_now_cs + val * 100))
    _probe_ko=$(find_module_path "xt_TPROXY.ko")

    while [ "$_attempt" -lt "$_max" ]; do
        _left=500
        if [ "$_deadline" -gt 0 ] && _uptime_cs; then
            _left=$((_deadline - _now_cs))
            [ "$_left" -gt 0 ] || break
        fi
        if ip route show default 2>/dev/null | grep -q '^default'; then
            [ "$_left" -le 500 ] || _left=500
            _timeout=$(printf '%d.%02d' "$((_left / 100))" "$((_left % 100))")
            if api_policy_json=$(curl_api -m "$_timeout" "${url_server}/${url_policy}" 2>/dev/null) &&
               [ -n "$api_policy_json" ] &&
               printf '%s' "$api_policy_json" | jq -se 'length == 1 and (.[0] | type == "array" or type == "object")' >/dev/null 2>&1; then
                if [ -z "$_probe_ko" ] || grep -q '^xt_TPROXY ' /proc/modules 2>/dev/null ||
                   insmod "$_probe_ko" >/dev/null 2>&1; then
                    return 0
                fi
            else
                api_policy_json=""
            fi
        fi
        if [ "$_deadline" -gt 0 ] && _uptime_cs; then
            _left=$((_deadline - _now_cs))
            [ "$_left" -gt 0 ] || break
            if [ "$_left" -lt 15 ]; then usleep "$((_left * 10000))"; break; fi
        fi
        usleep 150000
        _attempt=$((_attempt + 1))
    done
    return 0
}

# Возвращает 0 если в xkeen.json явно задано "xkeen.keep_geoipset": false, иначе 1.
_keep_geoipset_flag() {
    if [ "${_xkeen_json_cache_set:-0}" = 1 ]; then
        case "$_xkeen_json_cache" in *keep_geoipset*|*"\u"*) ;; *) printf '1'; return 0 ;; esac
    fi
    [ -f "$xkeen_config" ] || { printf '1'; return 0; }
    _xkeen_cached_json | jq -sr '
        if length == 1 then .[0] else {} end |
        if type == "object" and (.xkeen | type == "object") and (.xkeen.keep_geoipset == false) then
            "0"
        else "1" end
    ' 2>/dev/null || printf '1'
}

# Остановка прокси-клиента
proxy_stop() {
    _acquire_proxy_mutex
    _pstop_mutex_rc=$?
    if [ "$_pstop_mutex_rc" -eq 1 ]; then
        _pstop_wait=0
        while [ "$_pstop_wait" -lt 5 ]; do
            sleep 1
            _acquire_proxy_mutex
            _pstop_mutex_rc=$?
            [ "$_pstop_mutex_rc" -ne 1 ] && break
            _pstop_wait=$((_pstop_wait + 1))
        done
        if [ "$_pstop_mutex_rc" -eq 1 ]; then
            log_warning_terminal "Остановка занята другим процессом, повторите команду"
            return 1
        fi
    fi
    if [ "$_pstop_mutex_rc" -eq 0 ]; then
        trap '_release_proxy_mutex; trap - INT TERM HUP EXIT' INT TERM HUP EXIT
    fi
    _ps_keep_geo=$(_keep_geoipset_flag)
    if ! proxy_status; then
        echo -e "  ${yellow}XKeen${reset} ${red}не запущен${reset}"
        if ! _cf_keep_geo="$_ps_keep_geo" clean_firewall; then
            log_warning_terminal "Не удалось очистить правила firewall; состояние остановки не изменено"
            if [ "$_pstop_mutex_rc" -eq 0 ]; then
                _release_proxy_mutex
                trap - INT TERM HUP EXIT
            fi
            return 1
        fi
        rm -f "$xkeen_rundir/ready"
        cleanup_fd_monitor
    else
        [ -n "${mode_proxy:-}" ] || mode_proxy=$(awk -F= '/^mode_proxy=/{print $2; exit}' "$file_netfilter_hook" 2>/dev/null | tr -d "\"'")
        [ -f "$xkeen_rundir/coldstart.lock" ] || log_router "notice" "Инициирована остановка XKeen"
        attempt=1
        _stop_cleanup_done=0
        while [ "$attempt" -le "$start_attempts" ]; do
            if ! _cf_keep_geo="$_ps_keep_geo" clean_firewall; then
                log_warning_terminal "Не удалось очистить правила firewall; работающий прокси оставлен без изменений"
                if [ "$_pstop_mutex_rc" -eq 0 ]; then
                    _release_proxy_mutex
                    trap - INT TERM HUP EXIT
                fi
                return 1
            fi
            rm -f "$xkeen_rundir/ready"
            if [ "$_stop_cleanup_done" -eq 0 ]; then
                cleanup_fd_monitor
                _stop_cleanup_done=1
            fi
            killall -q "$name_client" 2>/dev/null
            _stop_attempt=0
            while [ "$_stop_attempt" -lt 30 ]; do
                pidof "$name_client" >/dev/null 2>&1 || break
                _stop_attempt=$((_stop_attempt + 1))
                usleep 50000
            done
            unset _stop_attempt
            if pidof "$name_client" >/dev/null 2>&1; then
                killall -q -9 "$name_client" 2>/dev/null
                usleep 200000
            fi
            if ! proxy_status; then
                echo -e "  ${yellow}XKeen${reset} ${red}остановлен${reset}"
                [ -f "$xkeen_rundir/coldstart.lock" ] || log_router "notice" "XKeen успешно остановлен"
                _release_coldstart_guard
                if [ "$_pstop_mutex_rc" -eq 0 ]; then
                    _release_proxy_mutex
                    trap - INT TERM HUP EXIT
                fi
                _run_user_hook post_stop
                return 0
            fi
            attempt=$((attempt + 1))
        done
        echo -e "  ${red}Не удалось остановить${reset} ${yellow}XKeen${reset}"
        log_error_terminal "Не удалось остановить ${yellow}XKeen${reset}"
    fi
    if [ "$_pstop_mutex_rc" -eq 0 ]; then
        _release_proxy_mutex
        trap - INT TERM HUP EXIT
    fi
}

# Менеджер команд
_cmd_rc=0
case "$1" in
    start)
        # start без аргумента обработан в раннем диспетчере (вверху файла)
        _xkeen_create_ext_ipsets
        proxy_start "$2"
        _cmd_rc=$?
    ;;
    stop)
        proxy_stop
        _cmd_rc=$?
        if [ "$_cmd_rc" -eq 0 ] && [ -f "$xkeen_rundir/renew.clients" ]; then
            if _acquire_proxy_mutex; then
                if proxy_status || ! _renew_sync stop; then _cmd_rc=1; fi
                _release_proxy_mutex
            else
                _cmd_rc=1
            fi
        fi
        ;;
    status) cmd_status; _cmd_rc=$? ;;
    dscp)
        if [ "$dscp_enable" != "off" ]; then
            echo
            print_dscp_force_proxy_status
        fi
        ;;
    restart)
        _rs_fail=0
        if [ "$killswitch" = "on" ] && [ -f "$xkeen_rundir/ks.hold" ]; then
            # Блокировка уже стоит (например, после аварийной очистки, когда
            # хук обнулён): сохраняем её до применения перехвата.
            keep_killswitch="on"
        elif [ "$killswitch" = "on" ] && [ -f "$file_netfilter_hook" ]; then
            _rs_mode=$(awk '/^mode_proxy=/{ v = $0; sub(/^mode_proxy=/, "", v); gsub(/['\''"]/, "", v); print v; exit }' "$file_netfilter_hook" 2>/dev/null)
            if [ -n "$_rs_mode" ] && [ "$_rs_mode" != "Other" ]; then
                get_ipver_support
                _ks_load_marks_from_hook
                if enable_killswitch hold; then
                    keep_killswitch="on"
                else
                    _rs_fail=1
                    _cmd_rc=1
                    # Hold мог установиться частично (v4 да, v6 нет). Ядро
                    # живо — блокировка не нужна; откатываем всё установленное.
                    disable_killswitch || log_router "warn" "Не удалось откатить частично установленный Kill-switch"
                    log_router "err" "Перезапуск отменён: не удалось установить hold Kill-switch"
                    printf '%s\n' "  ${red}Перезапуск отменён${reset}: действующее ядро проксирования оставлено запущенным, поскольку hold Kill-switch не установлен"
                fi
            fi
        fi
        if [ "$_rs_fail" -eq 0 ]; then
            # Старт только после успешной остановки: иначе ядро и правила
            # остались прежними, и restart сообщил бы о ложном успехе.
            if proxy_stop; then
                proxy_start "$2"
                _cmd_rc=$?
            else
                _cmd_rc=1
            fi
        fi
        if [ "$keep_killswitch" = "on" ] && [ -f "$xkeen_rundir/ks.hold" ]; then
            log_router "warn" "Перезапуск не завершён: Kill-switch остаётся включённым до успешного start или явного stop"
            printf '%s\n' "  ${yellow}Kill-switch${reset} остаётся включённым: трафик политики заблокирован."
            printf '%s\n' "  Снять блокировку: ${green}xkeen -stop${reset} (остановить) или повторить ${green}xkeen -restart${reset}"
        fi
        ;;
    cold_start)
        # Подстраховка: переписываем PID guard'а на свой ($$) на случай,
        # если caller-S05xkeen умер до того, как успел _set_coldstart_pid "$!".
        _set_coldstart_pid "$$"
        # Гарантированная задержка перед попыткой запуска прокси-клиента
        if [ -n "$init_delay" ] && [ "$init_delay" -gt 0 ] 2>/dev/null; then
            log_router "notice" "Ожидание готовности роутера (${init_delay} сек...)"
            sleep "$init_delay"
        fi
        # Re-spawn в чистый S05xkeen: sh-функции (wait_for_ready) не
        # наследуются через nohup sh -c, поэтому пробу зовём отсюда.
        wait_for_ready
        proxy_start ""
        _cmd_rc=$?
        ;;
    *)
        echo -e "  Команды: ${green}start on${reset} | ${red}stop${reset} | ${yellow}restart on${reset} | status"
        _cmd_rc=1
        ;;
esac

exit "$_cmd_rc"
