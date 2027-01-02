# Запрос на смену канала обновлений XKeen (Stable/Dev)
choice_channel_xkeen() {
    echo
    echo -e "  Текущий канал обновлений ${yellow}XKeen${reset}:"
    
    if [ "$xkeen_build" = "Stable" ]; then
        echo -e "  Стабильная версия (${green}Stable${reset})"
        echo
        echo "     1. Переключиться на канал разработки"
        echo "     0. Остаться на стабильной версии"
    else
        echo -e "  Версия в разработке (${green}$xkeen_build${reset})"
        echo
        echo "     1. Переключиться на стабильную версию"
        echo "     0. Остаться на версии разработки"
    fi

    echo
    while true; do
        read -r -p "  Ваш выбор: " choice || { echo; return 1; }
        if echo "$choice" | grep -qE '^[0-1]$'; then
            case "$choice" in
                1)
                    if [ "$xkeen_build" = "Stable" ]; then
                        choice_build="Dev"
                    else
                        choice_build="Stable"
                    fi
                    return 0
                    ;;
                0)
                    echo "  Остаёмся на текущей ветке XKeen"
                    return 0
                    ;;
            esac
        else
            echo -e "  ${red}Некорректный ввод${reset}"
        fi
    done
}

change_channel_xkeen() {
    echo
    if [ "$choice_build" = "Stable" ]; then
        # Сохраняем канал фактически установленной сборки до перезаписи xkeen_build:
        # после переключения на Stable сравнение версий (-uk) должно видеть, что на роутере осталась dev-сборка
        if [ "$xkeen_build" != "Stable" ]; then
            if grep -q '^xkeen_installed_build=' "$xkeen_var_file"; then
                sed -i 's/^xkeen_installed_build="[^"]*"/xkeen_installed_build="'"$xkeen_build"'"/' "$xkeen_var_file"
            else
                sed -i '/^xkeen_build=/i xkeen_installed_build="'"$xkeen_build"'"' "$xkeen_var_file"
            fi
        fi
        sed -i 's/^xkeen_build="[^"]*"/xkeen_build="Stable"/' "$xkeen_var_file"
        if grep -q '^xkeen_build="Stable"$' "$xkeen_var_file"; then
            echo -e "  Канал получения обновлений ${yellow}XKeen${reset} переключен на ${green}стабильную ветку${reset}"
        else
            echo -e "  ${red}Возникла ошибка${reset} при переключении канала обновлений"
            unset choice_build
            return 1
        fi
    elif [ "$choice_build" = "Dev" ]; then
        sed -i 's/^xkeen_build="[^"]*"/xkeen_build="Dev"/' "$xkeen_var_file"
        if grep -q '^xkeen_build="Dev"$' "$xkeen_var_file"; then
            echo -e "  Канал получения обновлений ${yellow}XKeen${reset} переключен на ${green}ветку разработки${reset}"
        else
            echo -e "  ${red}Возникла ошибка${reset} при переключении канала обновлений"
            unset choice_build
            return 1
        fi
    fi
    if [ -n "$choice_build" ]; then
        echo
        echo -e "  Командой ${green}xkeen -uk${reset} вы можете обновить ${yellow}XKeen${reset} до последней версии в выбранной ветке"
    fi
}

change_ipv6_support() {
    check_ipv6_active && ip6_supported="true" || ip6_supported="false"

    if [ "$1" = "on" ]; then
        if [ "$ip6_supported" = "true" ]; then
            echo -e "\n  Поддержка IPv6 в KeeneticOS ${green}уже включена${reset}"
            return 0
        fi
        desired_state="on"
    elif [ "$1" = "off" ]; then
        if [ "$ip6_supported" = "false" ]; then
            echo -e "\n  Поддержка IPv6 в KeeneticOS ${green}уже отключена${reset}"
            return 0
        fi
        desired_state="off"
    else
        echo
        echo -e "  Текущее состояние IPv6 в ${yellow}KeeneticOS${reset}:"
        if [ "$ip6_supported" = "true" ]; then
            echo -e "  IPv6 ${green}включён${reset}"
            echo
            echo "     1. Отключить IPv6"
            echo "     0. Оставить без изменений"
            desired_state="off"
        else
            echo -e "  IPv6 ${green}отключён${reset}"
            echo
            echo "     1. Включить IPv6"
            echo "     0. Оставить без изменений"
            desired_state="on"
        fi

        echo
        while true; do
            read -r -p "  Ваш выбор: " choice || { echo; return 1; }
            if echo "$choice" | grep -qE '^[0-1]$'; then
                case "$choice" in
                    0) 
                        echo
                        if [ "$ip6_supported" = "true" ]; then
                            echo -e "  Поддержка IPv6 в KeeneticOS ${green}оставлена включённой${reset}"
                        else
                            echo -e "  Поддержка IPv6 в KeeneticOS ${green}оставлена отключённой${reset}"
                        fi
                        return 0 
                        ;;
                    1) break ;;
                esac
            else
                echo -e "  ${red}Некорректный ввод${reset}"
            fi
        done
    fi

    if [ -f "$initd_file" ]; then
        sed -i "s/^ipv6_support=\"[a-z]*\"/ipv6_support=\"$desired_state\"/" "$initd_file"
        _ipv6_ndm_ok=true

        if [ "$desired_state" = "off" ]; then
            sysctl -w net.ipv6.conf.default.disable_ipv6=1 >/dev/null 2>&1
            for dir in /proc/sys/net/ipv6/conf/*; do
                [ -d "$dir" ] || continue
                iface="${dir##*/}"
                case "$iface" in
                    all|ezcfg0|t2s*) continue ;;
                    *) [ -f "$dir/disable_ipv6" ] && echo "1" > "$dir/disable_ipv6" 2>/dev/null ;;
                esac
            done
            ndmc -c 'ipv6 subnet Default' >/dev/null 2>&1 || _ipv6_ndm_ok=false
            ndmc -c 'no ipv6 subnet Default' >/dev/null 2>&1 || _ipv6_ndm_ok=false
            ndmc -c 'system configuration save' >/dev/null 2>&1 || _ipv6_ndm_ok=false
        else
            sysctl -w net.ipv6.conf.all.disable_ipv6=0 >/dev/null 2>&1
            sysctl -w net.ipv6.conf.default.disable_ipv6=0 >/dev/null 2>&1
            ndmc -c 'ipv6 subnet Default' >/dev/null 2>&1 || _ipv6_ndm_ok=false
            ndmc -c 'system configuration save' >/dev/null 2>&1 || _ipv6_ndm_ok=false
        fi

        # Перезапуск прокси-клиента, если запущен
        _ipv6_restart_ok=true
        if pidof xray >/dev/null || pidof mihomo >/dev/null; then
            echo && echo -e "  ${yellow}Выполняется${reset}. Пожалуйста, подождите..."
            if ! "$initd_file" restart on >/dev/null 2>&1; then
                _ipv6_restart_ok=false
            fi
        fi

        # Проверка и вывод результата
        if [ "$desired_state" = "off" ]; then
            echo
            if [ "$_ipv6_ndm_ok" = true ] && ! check_ipv6_active; then
                echo -e "  Поддержка IPv6 в KeeneticOS ${green}отключена${reset}"
                echo -e "  ${red}Дополнительно убедитесь, что IPv6 отключен в веб-интерфейсе роутера${reset}"
            else
                echo -e "  ${red}Ошибка${reset} при выключении IPv6"
                return 1
            fi
        else
            echo
            _ipv6_disable_state=$(sysctl -n net.ipv6.conf.all.disable_ipv6 2>/dev/null)
            if [ "$_ipv6_ndm_ok" = true ] && [ "$_ipv6_disable_state" = 0 ]; then
                echo -e "  Поддержка IPv6 в KeeneticOS ${green}включена${reset}"
            else
                echo -e "  ${red}Ошибка${reset} при включении IPv6"
                return 1
            fi
        fi
        if [ "$_ipv6_restart_ok" != true ]; then
            echo -e "  ${red}Ошибка${reset} при перезапуске XKeen после изменения IPv6"
            return 1
        fi
    else
        echo -e "  ${red}Ошибка${reset}: Не найден файл автозапуска ${yellow}S05xkeen${reset}"
        return 1
    fi
}

# Возвращает 0, если резервное копирование отключено (backup=off).
# Необязательный аргумент — init-скрипт, в котором искать параметр
# (по умолчанию текущий $initd_file).
choice_backup_xkeen() {
    _cb_file="${1:-$initd_file}"
    [ -f "$_cb_file" ] || return 1
    backup_value=$(awk -F= '/^[[:space:]]*backup[[:space:]]*=/ { gsub(/"| /,"",$2); print tolower($2); exit }' "$_cb_file")
    unset _cb_file
    [ "$backup_value" = "off" ]
}

choice_autostart_xkeen() {
    # Автоустановка (xkeen -i auto autostart=on|off)
    # Явно заданный autostart= имеет приоритет; если параметр не задан, то
    # прежний выбор пользователя (start_auto="off") сохраняется, как и в интерактивном режиме
    if [ "$autoinstall_mode" = "true" ]; then
        if [ "$auto_autostart_set" != "true" ] && [ -f "$initd_file" ] && grep -q 'start_auto="off"' "$initd_file"; then
            echo
            return 1
        fi
        # bypass_autostart_msg скрывает служебные сообщения toggle_param
        # ("уже включено" и "Новое состояние"), итог выводим сами
        bypass_autostart_msg="yes"
        change_autostart_xkeen "$auto_autostart"
        _cax_rc=$?
        unset bypass_autostart_msg
        if [ "$_cax_rc" -eq 0 ]; then
            if [ "$auto_autostart" = "on" ]; then
                echo -e "  Автозагрузка XKeen ${green}включена${reset}"
            else
                echo -e "  Автозагрузка XKeen ${light_blue}отключена${reset}"
            fi
        else
            case " ${auto_failed:-} " in
                *" autostart "*) ;;
                *) auto_failed="${auto_failed:+$auto_failed }autostart" ;;
            esac
        fi
        echo
        return 0
    fi

    if [ -f "$initd_file" ] && grep -q 'start_auto="off"' "$initd_file"; then
        echo
        return 1
    fi

    if choice_menu \
        "Добавить ${yellow}XKeen${reset} в автозагрузку при включении роутера?" \
        "Да" \
        "Нет"; then
        echo -e "  Автозагрузка XKeen ${green}включена${reset}"
        echo
        return 0
    else
        bypass_autostart_msg="yes"
        change_autostart_xkeen
        _cax_rc=$?
        unset bypass_autostart_msg
        return "$_cax_rc"
    fi
}

choice_redownload_xkeen() {
    redownload_xkeen=""
    choice_menu \
        "Выберите вариант переустановки ${yellow}XKeen${reset}" \
        "Загрузить дистрибутив XKeen из интернета" \
        "Локальная переустановка XKeen" \
        "Отмена"
    case $? in
        0) redownload_xkeen="yes" ;;
        2) redownload_xkeen="" ;;
        *) exit 0 ;;
    esac
}

choice_remove() {
    if choice_menu \
        "Вы действительно хотите ${red}удалить ${choice_for_remove}${reset}?" \
        "Да, хочу удалить" \
        "Нет, передумал(а)"; then
        return 0
    else
        exit 0
    fi
}

check_file_descriptors() {
    pid=""
    if pid=$(pidof xray | awk '{print $1}') && [ -n "$pid" ]; then
        name_client="xray"
    elif pid=$(pidof mihomo | awk '{print $1}') && [ -n "$pid" ]; then
        name_client="mihomo"
    else
        echo -e "\n  Команда работает только при работающем ${yellow}XKeen${reset}"
        return 1
    fi
    set_core_title "$name_client"

    fd_count=$(ls /proc/"$pid"/fd | wc -l)

    maxfd=$(grep 'Max open files' "/proc/$pid/limits" | awk '{print $4}')

    echo -e "\n  Ядро ${light_blue}$core_title${reset} сейчас открыло файловых дескрипторов - ${green}$fd_count${reset}"
    echo -e "  Лимит файловых дескрипторов для вашего роутера - ${green}$maxfd${reset}"
    echo -e "\n  При высоких значениях открытых файловых дескрипторов,"
    echo -e "  можете включить их контроль командой ${yellow}xkeen -fd${reset}"
}

warn_proxy_dns() {
    echo
    echo -e "  ${red}Внимание!${reset} Данная настройка устарела и не рекомендуется"
    echo "  Включайте перехват, только если понимаете, зачем это нужно"
    echo
    echo -e "  ${green}Рекомендуемый${reset} способ настройки проксирования DNS по ссылке:"
    echo "  https://github.com/jameszeroX/XKeen/wiki/DNS-over-VLESS"
}

change_proxy_dns() {
    toggle_param "proxy_dns" "перехвата DNS" "restart" "$1"
}

change_autostart_xkeen() {
    toggle_param "start_auto" "автозапуска XKeen" "none" "$1"
}

change_file_descriptors() {
    toggle_param "check_fd" "контроля файловых дескрипторов" "restart" "$1"
}

change_proxy_router() {
    toggle_param "proxy_router" "проксирования трафика Entware" "restart" "$1"
}

change_pbr_strict() {
    toggle_param "pbr_strict" "strict PBR-проверки для исходящих подключений Xray/Mihomo" "restart" "$1"
}

change_killswitch() {
    local state tmp bak bak_tmp rc
    state="$1"
    [ "$state" = "on" ] || [ "$state" = "off" ] || return 1
    [ -f "$xkeen_config" ] || { echo -e "  ${red}Ошибка${reset}: не найден xkeen.json"; return 1; }
    command -v jq >/dev/null 2>&1 || { echo -e "  ${red}Ошибка${reset}: требуется jq"; return 1; }

    validate_xkeen_json_syntax || return 1

    echo

    bak="${xkeen_config}.bak"
    bak_tmp="${bak}.tmp.$$"
    tmp="${xkeen_config}.tmp.$$"
    if ! rm -f "$bak_tmp" 2>/dev/null \
        || ! cp "$xkeen_config" "$bak_tmp" 2>/dev/null \
        || [ ! -f "$bak_tmp" ] \
        || ! mv -f "$bak_tmp" "$bak"; then
        rm -f "$bak_tmp" "$tmp"
        echo -e "  ${red}Ошибка${reset}: не удалось сохранить копию xkeen.json"
        return 1
    fi

    # jc_set_path правит только ключ .xkeen.killswitch текстовой хирургией —
    # весь остальной файл, включая комментарии, остаётся побайтово нетронутым
    # (в отличие от прежнего варианта через голый jq, который комментарии
    # молча стирал целиком по всему файлу).
    jc_set_path "xkeen.killswitch" "\"$state\"" "$xkeen_config" > "$tmp"; rc=$?

    if { [ "$rc" = 0 ] || [ "$rc" = 1 ]; } \
        && strip_json_comments "$tmp" | jq -e . >/dev/null 2>&1 \
        && chmod 600 "$tmp" && mv -f "$tmp" "$xkeen_config"; then
        echo -e "  Kill-switch ${green}${state}${reset}"
    else
        rm -f "$tmp"
        echo -e "  ${red}Ошибка${reset}: не удалось сохранить настройку kill-switch"
        return 1
    fi
}

show_killswitch_status() {
    state="off"
    [ -f "$xkeen_config" ] && state=$(strip_json_comments "$xkeen_config" | jq -r '.xkeen.killswitch // "off"' 2>/dev/null)
    echo
    [ "$state" = "on" ] && echo -e "  Kill-switch: ${green}включён${reset}" || echo -e "  Kill-switch: ${red}выключен${reset}"
}

_pbr_hex_to_decimal() {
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

_pbr_format_single_line_error() {
    printf '%s' "$1" | tr '\n' ' ' | sed 's/[[:space:]]\{1,\}/ /g; s/^ //; s/ $//'
}

# Допустимое имя - как в S05xkeen (_is_valid_policy_name): после обрезки
# пробелов не пустое, без '|' и без управляющих символов.
_pbr_clean_policy_name() {
    _pbr_pn=$(printf '%s' "$1" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
    [ -n "$_pbr_pn" ] || return 1
    case "$_pbr_pn" in *"|"*) return 1 ;; esac
    [ "$(printf '%s' "$_pbr_pn" | tr -d '\000-\037\177')" = "$_pbr_pn" ] || return 1
    printf '%s' "$_pbr_pn"
}

# Имена встроенных политик: .xkeen.policy_name / .xkeen.policy_full_name
# из xkeen.json, иначе xkeen / xkeen_full. Правила те же, что в S05xkeen
# (load_json_settings): не строка или недопустимое имя -> значение по
# умолчанию; имена совпали (без учёта регистра) -> оба по умолчанию.
# Результат - в main_policy_name / full_policy_name.
_pbr_resolve_policy_names() {
    main_policy_name="xkeen"
    full_policy_name="xkeen_full"
    [ -f "$xkeen_config" ] || return 0

    _pbr_cfg=$(strip_json_comments "$xkeen_config" 2>/dev/null)
    _pbr_raw_main=$(printf '%s' "$_pbr_cfg" | jq -r '.xkeen.policy_name | strings' 2>/dev/null)
    _pbr_raw_full=$(printf '%s' "$_pbr_cfg" | jq -r '.xkeen.policy_full_name | strings' 2>/dev/null)

    _pbr_custom_main=$(_pbr_clean_policy_name "$_pbr_raw_main") || _pbr_custom_main=""
    _pbr_custom_full=$(_pbr_clean_policy_name "$_pbr_raw_full") || _pbr_custom_full=""

    _pbr_cmp_main=$(printf '%s' "${_pbr_custom_main:-$main_policy_name}" | tr '[:upper:]' '[:lower:]')
    _pbr_cmp_full=$(printf '%s' "${_pbr_custom_full:-$full_policy_name}" | tr '[:upper:]' '[:lower:]')
    if [ "$_pbr_cmp_main" = "$_pbr_cmp_full" ]; then
        _pbr_custom_main=""
        _pbr_custom_full=""
    fi

    [ -n "$_pbr_custom_main" ] && main_policy_name="$_pbr_custom_main"
    [ -n "$_pbr_custom_full" ] && full_policy_name="$_pbr_custom_full"
    return 0
}

show_pbr_policy_codes() {
    policy_api_url="127.0.0.1:79/rci/show/ip/policy"
    _pbr_resolve_policy_names

    echo
    api_policy_json=$(curl_api "$policy_api_url" 2>/dev/null)
    if [ -z "$api_policy_json" ]; then
        echo -e "  ${red}Ошибка${reset}: Не удалось получить список политик из веб-интерфейса Keenetic"
        return 1
    fi

    if ! printf '%s' "$api_policy_json" | jq -e . >/dev/null 2>&1; then
        api_policy_error=$(_pbr_format_single_line_error "$(printf '%s' "$api_policy_json" | jq -e . 2>&1 >/dev/null)")
        [ -z "$api_policy_error" ] && api_policy_error="невалидный JSON"
        echo -e "  ${red}Ошибка${reset}: API политик Keenetic вернул невалидный JSON: $api_policy_error"
        return 1
    fi

    main_policy_mark=$(printf '%s' "$api_policy_json" | jq -r --arg pname "$main_policy_name" '
        .[] | select((.description // "" | ascii_downcase) == ($pname | ascii_downcase)) | .mark // empty
    ' 2>&1)
    main_policy_mark_rc=$?
    if [ "$main_policy_mark_rc" -ne 0 ]; then
        main_policy_error=$(_pbr_format_single_line_error "$main_policy_mark")
        [ -z "$main_policy_error" ] && main_policy_error="Не удалось обработать список политик Keenetic"
        echo -e "  ${red}Ошибка${reset}: $main_policy_error"
        return 1
    fi
    main_policy_mark=$(printf '%s\n' "$main_policy_mark" | sed -n '1p')

    full_policy_mark=$(printf '%s' "$api_policy_json" | jq -r --arg pname "$full_policy_name" '
        .[] | select((.description // "" | ascii_downcase) == ($pname | ascii_downcase)) | .mark // empty
    ' 2>&1)
    full_policy_mark_rc=$?
    if [ "$full_policy_mark_rc" -ne 0 ]; then
        full_policy_error=$(_pbr_format_single_line_error "$full_policy_mark")
        [ -z "$full_policy_error" ] && full_policy_error="Не удалось обработать список политик Keenetic"
        echo -e "  ${red}Ошибка${reset}: $full_policy_error"
        return 1
    fi
    full_policy_mark=$(printf '%s\n' "$full_policy_mark" | sed -n '1p')

    user_policy_marks=""
    if [ -f "$xkeen_config" ]; then
        xkeen_config_clean=$(strip_json_comments "$xkeen_config")
        if ! printf '%s' "$xkeen_config_clean" | jq -e . >/dev/null 2>&1; then
            xkeen_config_error=$(_pbr_format_single_line_error "$(printf '%s' "$xkeen_config_clean" | jq -e . 2>&1 >/dev/null)")
            [ -z "$xkeen_config_error" ] && xkeen_config_error="xkeen.json содержит невалидный JSON"
            echo -e "  ${red}Ошибка${reset}: ${yellow}xkeen.json${reset}: $xkeen_config_error"
            return 1
        fi

        user_policy_marks=$(printf '%s' "$api_policy_json" | jq -r --argjson user_cfg "$xkeen_config_clean" '
            ($user_cfg.xkeen.policy // []) as $up |
            .[] as $api |
            $up[] |
            select((.name // "" | ascii_downcase) == ($api.description // "" | ascii_downcase)) |
            "\(.name)|\($api.mark // "")"
        ' 2>&1)
        user_policy_marks_rc=$?
        if [ "$user_policy_marks_rc" -ne 0 ]; then
            user_policy_error=$(_pbr_format_single_line_error "$user_policy_marks")
            [ -z "$user_policy_error" ] && user_policy_error="Не удалось сопоставить пользовательские политики из xkeen.json"
            echo -e "  ${red}Ошибка${reset}: ${yellow}xkeen.json${reset}: $user_policy_error"
            return 1
        fi
    fi

    echo -e "  Коды политик Keenetic для ${yellow}mark${reset} / ${yellow}routing-mark${reset}:"
    echo

    if [ -n "$main_policy_mark" ]; then
        main_policy_dec=$(_pbr_hex_to_decimal "$main_policy_mark" 2>/dev/null)
        echo "${main_policy_name}=${main_policy_dec}"
    else
        echo "${main_policy_name}="
    fi

    if [ -n "$full_policy_mark" ]; then
        full_policy_dec=$(_pbr_hex_to_decimal "$full_policy_mark" 2>/dev/null)
        [ -n "$full_policy_dec" ] && echo "${full_policy_name}=${full_policy_dec}"
    fi

    if [ -n "$user_policy_marks" ]; then
        printf '%s\n' "$user_policy_marks" | while IFS='|' read -r policy_name policy_mark; do
            [ -n "$policy_name" ] || continue
            [ -n "$policy_mark" ] || continue
            policy_dec=$(_pbr_hex_to_decimal "$policy_mark" 2>/dev/null) || continue
            echo "${policy_name}=${policy_dec}"
        done
    fi

    echo
    echo "  Для mark / routing-mark используйте только число справа от '='"
}

show_pbr_strict_status() {
    echo
    if [ ! -f "$initd_file" ]; then
        echo -e "  ${red}Ошибка${reset}: Не найден файл ${yellow}S05xkeen${reset}"
        return 1
    fi

    current_state=$(grep -m 1 -E '^[[:space:]]*pbr_strict=' "$initd_file" | cut -d'=' -f2 | tr -d '"[:space:]')
    [ -z "$current_state" ] && current_state="off"

    if [ "$current_state" = "on" ]; then
        echo -e "  Strict PBR-проверка ${green}включена${reset}"
        echo -e "  XKeen проверяет, что исходящие подключения ${yellow}Xray/Mihomo${reset} используют корректный mark/routing-mark политики Keenetic"
    else
        echo -e "  Strict PBR-проверка ${red}выключена${reset}"
        echo -e "  XKeen не проверяет mark/routing-mark перед запуском"
        echo -e "  Если mark/routing-mark уже указан в конфиге ${yellow}Xray/Mihomo${reset}, он продолжит применяться самим ядром/системой"
    fi
    echo -e "  Управление: ${yellow}xkeen -pbr on${reset} | ${yellow}xkeen -pbr off${reset} | ${yellow}xkeen -pbr status${reset} | ${yellow}xkeen -pbr codes${reset}"
}

change_extended_msg() {
    toggle_param "extended_msg" "расширенных сообщений при запуске XKeen" "none" "$1"
}

change_backup_xkeen() {
    toggle_param "backup" "резервного копирования XKeen при обновлении" "none" "$1"
}

change_aghfix_xkeen() {
    toggle_param "aghfix" "отображения клиентов XKeen под своими IP в журнале AdGuard Home" "restart" "$1"
}

change_dscp_proxy() {
    toggle_param "dscp_enable" "маршрутизации по DSCP-меткам" "restart" "$1"
}

change_start_verbose() {
    toggle_param "start_verbose" "информации при старте XKeen" "none" "$1"
}
