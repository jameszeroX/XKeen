# Функция для удаления GeoIPSET
delete_geoipset() {
    while true; do
        printf "\n  Желаете удалить российские IP-адреса из исключений проксирования?\n\n"
        printf "     1. Да. Загруженные файлы подсетей будут удалены, а списки очищены\n"
        printf "     0. Нет. Отмена удаления\n\n"
        printf "  Ваш выбор: "
        # Без TTY (cron, ssh без -t) read получает EOF: код возврата ненулевой,
        # choice остаётся пустым, попадает в ветку * — while true крутится
        # без блокировки на read, CPU-spin. Трактуем EOF как явный ввод 0.
        read -r choice || choice=0

        case "$choice" in
            0)
                echo
                printf "  Отмена удаления списков GeoIPSET.\n\n"
                return 0
                ;;
            1)
                echo
                break
                ;;
            *)
                printf "  Неверный ввод. Пожалуйста, введите 1 или 0.\n"
                ;;
        esac
    done

    delete_geoipset_key || return 1
    printf "  Списки исключений GeoIPSET ${green}успешно удалены${reset}\n\n"
    return 0
}

delete_geoipset_key() {
    local set_name names rc=0
    for set_name in geo_exclude geo_exclude6; do
        if ! ipset flush "$set_name" 2>/dev/null; then
            # Отсутствующий набор уже очищен.
            if names=$(ipset list -n 2>/dev/null) &&
                ! printf '%s\n' "$names" | grep -Fxq "$set_name"; then
                continue
            fi
            echo "  Не удалось очистить ipset $set_name" >&2
            rc=1
        fi
    done
    rm -f /tmp/.xkeen/geo_exclude.stamp /tmp/.xkeen/geo_exclude6.stamp \
        "$ru_exclude_ipv4" "$ru_exclude_ipv6" || rc=1
    return "$rc"
}
