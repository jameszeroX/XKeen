# Функция для установки XKeen
install_xkeen() {
    xkeen_archive="$tmp_ram/xkeen.tar.gz"

    # Проверка наличия архива XKeen
    if [ -f "$xkeen_archive" ]; then
        # Валидация целостности архива
        if ! tar -tzf "$xkeen_archive" >/dev/null 2>&1; then
            echo -e "  ${red}Ошибка${reset}: Архив XKeen повреждён или имеет неверный формат"
            rm -f "$xkeen_archive"
            return 1
        fi

        # Unpack away from the live tree, verify, then replace directories
        # using the .old dance so interruption retains a usable installation.
        stage_dir="$install_dir/.xkeen.stage.$$"
        rm -rf "$stage_dir"
        mkdir -p "$stage_dir" || {
            echo -e "  ${red}Ошибка${reset}: Не удалось создать временный каталог для распаковки"
            rm -f "$xkeen_archive"
            return 1
        }
        if ! tar -xzf "$xkeen_archive" -C "$stage_dir" \
            || [ ! -s "$stage_dir/xkeen" ] || [ ! -s "$stage_dir/_xkeen/import.sh" ] \
            || ! sh -n "$stage_dir/xkeen" || ! sh -n "$stage_dir/_xkeen/import.sh" \
            || ! chmod +x "$stage_dir/xkeen"; then
            echo -e "  ${red}Ошибка${reset}: Не удалось подготовить xkeen и _xkeen/import.sh"
            rm -rf "$stage_dir" "$xkeen_archive"
            return 1
        fi
        if ! mv "$stage_dir/xkeen" "$install_dir/xkeen.new"; then
            rm -rf "$stage_dir"
            return 1
        fi
        if ! rm -f "$install_dir/xkeen.old" || ! rm -rf "$install_dir/.xkeen.old"; then
            rm -f "$install_dir/xkeen.new"
            rm -rf "$stage_dir"
            return 1
        fi

        _had_old_wrapper=0
        _had_old_modules=0
        if [ -e "$install_dir/xkeen" ]; then
            if ! mv "$install_dir/xkeen" "$install_dir/xkeen.old"; then
                rm -f "$install_dir/xkeen.new"
                rm -rf "$stage_dir"
                return 1
            fi
            _had_old_wrapper=1
        fi
        if [ -d "$install_dir/.xkeen" ]; then
            if ! mv "$install_dir/.xkeen" "$install_dir/.xkeen.old"; then
                if [ "$_had_old_wrapper" -eq 1 ]; then
                    mv "$install_dir/xkeen.old" "$install_dir/xkeen" || \
                        echo -e "  ${red}Ошибка${reset}: не удалось вернуть предыдущий XKeen wrapper"
                fi
                rm -f "$install_dir/xkeen.new"
                rm -rf "$stage_dir"
                return 1
            fi
            _had_old_modules=1
        fi

        if ! mv "$install_dir/xkeen.new" "$install_dir/xkeen"; then
            [ "$_had_old_wrapper" -eq 0 ] || mv "$install_dir/xkeen.old" "$install_dir/xkeen"
            [ "$_had_old_modules" -eq 0 ] || mv "$install_dir/.xkeen.old" "$install_dir/.xkeen"
            rm -rf "$stage_dir"
            return 1
        fi

        if ! mv "$stage_dir/_xkeen" "$install_dir/.xkeen"; then
            rm -f "$install_dir/xkeen"
            [ "$_had_old_wrapper" -eq 0 ] || mv "$install_dir/xkeen.old" "$install_dir/xkeen"
            [ "$_had_old_modules" -eq 0 ] || mv "$install_dir/.xkeen.old" "$install_dir/.xkeen"
            rm -rf "$stage_dir"
            return 1
        fi

        rm -f "$install_dir/xkeen.old" || return 1
        rm -rf "$install_dir/.xkeen.old" "$stage_dir" || return 1
    fi
    if [ -d "$log_dir/xkeen" ]; then
        if [ ! -e "$log_dir/xkeen/service.log" ] && [ ! -e "$log_dir/xkeen/service.log.1" ]; then
            rm -rf "$log_dir/xkeen"
        fi
    fi
    return 0
}

check_keen_mode() {
    [ "$(sysctl -n net.ipv4.ip_forward 2>/dev/null)" = "1" ] && return 0
    keen_mode="unsupported"
}

new_features() {
    if [ ! -d "$ipset_cfg" ]; then
        test_github
        smart_clear
        # Автоустановка (xkeen -uk auto): пустая строка в начале окна, как у остальных этапов
        auto_window_gap
        install_geoipset init

        if [ "$bypass_cron_geoipset" = "false" ] && [ "$info_update_geofile_cron" != "installed" ]; then
            smart_clear
            # Автоустановка: предыдущий этап (GeoIPSET) заканчивает вывод пустой строкой
            auto_window_gap "true"
            choice_update_cron
            update_cron_geofile_task || { echo -e "  ${red}Ошибка${reset}: задача cron не обновлена"; return 1; }
            smart_clear
            choice_cron_time
            install_cron || { echo -e "  ${red}Ошибка${reset}: задача cron не обновлена"; return 1; }
        fi
    fi
}
