# Функция для удаления cron задачи для GeoFile
delete_cron_geofile() {
    (
    mkdir -p "$cron_dir" || exit 1
    lock="$cron_dir/.xkeen-cron.lock"
    mkdir "$lock" 2>/dev/null || { echo "  crontab занят" >&2; exit 1; }
    trap 'rmdir "$lock"' EXIT
    trap 'exit 1' HUP INT TERM
    if [ -f "$cron_dir/$cron_file" ]; then
        write_tmp="$cron_dir/${cron_file}.tmp.$$"
        # install_dir - SSoT из 01_info_variable.sh, подключается раньше через import.sh
        # shellcheck disable=SC2154
        if awk -v exe="$install_dir/xkeen" '(NF < 7 || $6 != exe || $7 != "-ug") && $0 !~ /^[[:space:]]*$/' "$cron_dir/$cron_file" > "$write_tmp"; then
            mv -f "$write_tmp" "$cron_dir/$cron_file" || { rm -f "$write_tmp"; return 1; }
        else
            rm -f "$write_tmp"
            return 1
        fi
    fi
    )
}
