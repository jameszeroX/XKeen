# Функция для регистрации инициализационного скрипта cron
register_cron_initd() {
    # Проверка наличия пакета cron
    opkg list-installed 2>/dev/null | grep -q "^cron " && return

    # Определение переменных
    required_script_version="0.8"

    # Получение текущей версии скрипта
    if [ -e "${initd_cron}" ]; then
        script_version=$(grep 'version=' "${initd_cron}" | grep -o '[0-9.]\+')
    fi

    # Содержимое скрипта
    script_content='#!/bin/sh

# Информация о службе: Запуск / Остановка Cron
# version="0.8"

green="\\033[32m"
red="\\033[31m"
yellow="\\033[33m"
reset="\\033[0m" 

cron_initd="/opt/sbin/crond"

# Функция для проверки статуса cron
cron_status() {
    if pidof crond > /dev/null; then
        return 0 # Процесс существует и работает
    else
        return 1 # Процесс не существует
    fi
}

# Функция для запуска cron
start() {
    if cron_status; then
        printf "  Cron ${yellow}уже запущен${reset}\\n"
    else
        if $cron_initd -L /dev/null; then
            sleep 1
            if cron_status; then
                printf "  Cron ${green}запущен${reset}\\n"
                return 0
            fi
        fi
        printf "  Cron ${red}не удалось запустить${reset}\\n" >&2
        return 1
    fi
}

# Функция для остановки cron
stop() {
    if cron_status; then
        killall crond
        printf "  Cron ${yellow}остановлен${reset}\\n"
    else
        printf "  Cron ${red}не запущен${reset}\\n"
    fi
}

# Функция для перезапуска cron
restart() {
    stop > /dev/null 2>&1
    sleep 1
    if ! start > /dev/null 2>&1; then
        printf "  Cron ${red}не удалось перезапустить${reset}\\n" >&2
        return 1
    fi
    printf "  Cron ${green}перезапущен${reset}\\n"
    return 0
}

# Обработка аргументов командной строки
case "$1" in
    start)
        start
        ;;
    stop)
        stop
        ;;
    restart)
        restart
        ;;
    status)
        if cron_status; then
            printf "  Cron ${green}запущен${reset}\\n"
        else
            printf "  Cron ${red}не запущен${reset}\\n"
        fi
        ;;
    *)
        printf "  Команды: ${green}start${reset} | ${red}stop${reset} | ${yellow}restart${reset} | status\\n"
        ;;
esac

exit $?'
    
    # Создание или замена файла, если версия скрипта не соответствует требуемой версии 
    if [ "${script_version}" != "${required_script_version}" ]; then
        tmp_initd_cron="${initd_cron}.tmp.$$"
        echo -e "${script_content}" > "${tmp_initd_cron}"
        mv -f "${tmp_initd_cron}" "${initd_cron}" || rm -f "${tmp_initd_cron}"
        chmod +x "${initd_cron}"
    fi
}

# Обновление cron задач: удаляет только УСТАРЕВШИЕ задачи прежних версий XKeen,
# которые вызывали -ugi/-ugs/-ux/-uk без аргументов (интерактивно они в cron не работают).
# Задачи с аргументами (например, "-ux auto", "-um auto", "-ux v26.7.28") пользовательские
# и не затрагиваются. Устаревшей считается запись, где после ключа ничего нет
# либо сразу идёт перенаправление вывода/комментарий/конвейер.
update_cron_geofile_task() {
    (
    mkdir -p "$cron_dir" || exit 1
    lock="$cron_dir/.xkeen-cron.lock"
    mkdir "$lock" 2>/dev/null || { echo "  crontab занят" >&2; exit 1; }
    trap 'rmdir "$lock"' EXIT
    trap 'exit 1' HUP INT TERM
    if [ -f "$cron_dir/$cron_file" ]; then
        tmp_file="$cron_dir/${cron_file}.tmp.$$"
        grep -v -E "$install_dir/xkeen[[:space:]]+-(ugi|ugs|ux|uk)([[:space:]]*$|[[:space:]]+[>&#|])" "$cron_dir/$cron_file" > "$tmp_file"
        mv -f "$tmp_file" "$cron_dir/$cron_file" || rm -f "$tmp_file"
    fi
    )
}
