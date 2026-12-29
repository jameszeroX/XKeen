# Функция для удаления cron задачи для GeoFile
delete_cron_geofile() {
    if [ -f "$cron_dir/$cron_file" ]; then
        write_tmp="$cron_dir/${cron_file}.tmp.$$"
        # install_dir - SSoT из 01_info_variable.sh, подключается раньше через import.sh
        # shellcheck disable=SC2154
        if awk -v exe="$install_dir/xkeen" '($1 ~ /^#/ || NF < 7 || $6 != exe || $7 != "-ug") && $0 !~ /^[[:space:]]*$/' "$cron_dir/$cron_file" > "$write_tmp"; then
            mv -f "$write_tmp" "$cron_dir/$cron_file" || { rm -f "$write_tmp"; return 1; }
        else
            rm -f "$write_tmp"
            return 1
        fi
    fi
}
