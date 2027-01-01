# Функция для получения версии из xkeen API и сохранения ее в переменной
info_version_xkeen() {
    local max_attempts=1
    if [ -n "$retries_download" ] && [ "$retries_download" -gt 1 ] 2>/dev/null; then
        max_attempts=$retries_download
    fi
    local delay=${retry_delay_download:-2}

    local attempt=1
    local version=""

    while [ "$attempt" -le "$max_attempts" ]; do
        version=$(curl_with_timeout -s "$xkeen_api_url" | jq -r '.tag_name // .name // ""' 2>/dev/null)

        if [ -z "$version" ]; then
            if [ "$attempt" -eq 1 ]; then
                echo
                printf "  ${red}Нет доступа${reset} к ${yellow}GitHub API${reset}, пробуем ${yellow}jsDelivr${reset}...\n"
            fi
            version=$(curl_with_timeout -s "$xkeen_jsd_url" | jq -r '(.versions | first) // ""' 2>/dev/null)
        fi

        if [ -n "$version" ]; then
            break
        fi

        if [ "$attempt" -lt "$max_attempts" ]; then
            printf "  ${yellow}Повтор через %d сек${reset} (попытка %d из %d)...\n" "$delay" "$((attempt + 1))" "$max_attempts"
            sleep "$delay"
        fi

        attempt=$((attempt + 1))
    done

    if [ -z "$version" ]; then
        echo
        printf "  ${red}Нет доступа${reset} к ${yellow}jsDelivr${reset}\n"
        echo
        printf "${red}Ошибка${reset}: Не удалось получить версию ни с ${yellow}GitHub${reset}, ни с ${yellow}jsDelivr${reset}\n  Проверьте соединение с интернетом или повторите позже\n  Если ошибка сохраняется, воспользуйтесь возможностью OffLine установки:\n  https://github.com/jameszeroX/XKeen/wiki/Configuration#offline-установка\n"
        echo
        exit 1
    fi

    xkeen_github_version="${version}"
}

# Функция для сравнения версий XKeen
info_compare_xkeen() {
    if [ "$xkeen_current_version" = "$xkeen_github_version" ]; then
        # Одинаковые версии считаются актуальными только при совпадении каналов.
        # В стабильном канале dev-сборка той же версии заменяется на стабильную сборку безусловно
        if [ "$xkeen_build" = "Stable" ] && [ "${xkeen_installed_build:-Stable}" != "Stable" ]; then
            info_compare_xkeen="update"
        else
            info_compare_xkeen="actual"
        fi
    else
        info_compare_xkeen="update"
    fi
}

version_xkeen() {
    echo
    echo -e "  ${yellow}XKeen $xkeen_current_version $xkeen_build${reset} (время сборки: ${light_blue}$build_timestamp${reset})"
    info_xray
    info_mihomo

    if [ -f "$install_dir/xray" ] && [ -f "$initd_file" ] && grep -q 'name_client="xray"' "$initd_file" 2>/dev/null; then
        echo -e "  Ядро проксирования Xray версии ${yellow}$xray_current_version${reset}"
    elif [ -f "$install_dir/mihomo" ] && [ -f "$initd_file" ] && grep -q 'name_client="mihomo"' "$initd_file" 2>/dev/null; then
        echo -e "  Ядро проксирования Mihomo версии ${yellow}$mihomo_current_version${reset}"
        echo -e "  Парсер конфигурационных файлов Yq версии ${yellow}$yq_current_version${reset}"
    else
        echo -e "  Ядро проксирования ${red}не установлено${reset}"
    fi
}