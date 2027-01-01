# Информация об XKeen
about_xkeen() {
    echo
    printf "  Утилита ${green}XKeen${reset} предназначена для управления межсетевым\n  экраном роутера ${yellow}Keenetic${reset}, защищающим домашнюю сеть.\n  Разработчики ${red}не несут ответственности${reset} за использование\n  ${green}XKeen${reset} вне прямого назначения. Перед использованием убедитесь,\n  что ваши действия соответствуют законодательству вашей страны.\n  Использование ${green}XKeen${reset} в противоправных целях ${red}строго запрещено${reset}.\n"
}

# Справочная информация о параметрах запуска
help_xkeen() {
    echo
    echo -e "  ${yellow}Установка${reset}"
    echo -e "	-i		${italic}Основной режим установки XKeen + Xray + Mihomo + GeoFile/GeoIPSET${reset}"
    echo -e "	-i auto		${italic}Автоустановка${reset}"
    echo -e "	-io		${italic}OffLine установка XKeen${reset}"
    echo -e "	-toff		${italic}Отключение таймаута при медленной загрузке с GitHub (xkeen -i -toff)${reset}"
    echo -e "	-health		${italic}Базовая проверка исправности Entware перед установкой XKeen${reset}"
    echo
    echo -e "  ${green}Переустановка${reset}"
    echo -e "	-k		${italic}XKeen${reset}"
    echo -e "	-g		${italic}GeoFile${reset}"
    echo -e "	-gips		${italic}GeoIPSET${reset}"
    echo -e "	-ri		${italic}Пересоздать файл автозапуска XKeen в init.d${reset}"
    echo
    echo -e "  ${yellow}Обновление${reset}"
    echo -e "	-uk		${italic}XKeen${reset}"
    echo -e "	-ug		${italic}GeoFile/GeoIPSET${reset}"
    echo -e "	-ux		${italic}Xray (установка, повышение/понижение версии)${reset}"
    echo -e "	-um		${italic}Mihomo (установка, повышение/понижение версии)${reset}"
    echo -e "	-uy		${italic}Yq (установка/обновление)${reset}"
    echo
    echo -e "  ${yellow}Запланированная задача автообновления GeoFile/GeoIPSET${reset}"
    echo -e "	-ugc		${italic}Создание${reset}"
    echo -e "	-dgc		${italic}Удаление${reset}"
    echo
    echo -e "  ${green}Резервная копия XKeen${reset}"
    echo -e "	-kb		${italic}Создание${reset}"
    echo -e "	-kbr		${italic}Восстановление${reset}"
    echo
    echo -e "  ${green}Резервная копия конфигурации Xray${reset}"
    echo -e "	-xb		${italic}Создание${reset}"
    echo -e "	-xbr		${italic}Восстановление${reset}"
    echo
    echo -e "  ${green}Резервная копия конфигурации Mihomo${reset}"
    echo -e "	-mb		${italic}Создание${reset}"
    echo -e "	-mbr		${italic}Восстановление${reset}"
    echo
    echo -e "  ${red}Удаление${reset}"
    echo -e "	-remove		${italic}Полная деинсталляция XKeen${reset}"
    echo -e "	-dgs		${italic}GeoSite${reset}"
    echo -e "	-dgi		${italic}GeoIP${reset}"
    echo -e "	-dgips		${italic}GeoIPSET${reset}"
    echo -e "	-dx		${italic}Xray${reset}"
    echo -e "	-dm		${italic}Mihomo + Yq${reset}"
    echo -e "	-dk		${italic}XKeen${reset}"
    echo
    echo -e "  ${green}Порты проксирования${reset}"
    echo -e "	-ap		${italic}Добавить${reset}"
    echo -e "	-dp		${italic}Удалить${reset}"
    echo -e "	-cp		${italic}Посмотреть${reset}"
    echo
    echo -e "  ${green}Порты, исключённые из проксирования${reset}"
    echo -e "	-ape		${italic}Добавить${reset}"
    echo -e "	-dpe		${italic}Удалить${reset}"
    echo -e "	-cpe		${italic}Посмотреть${reset}"
    echo
    echo -e "  ${light_blue}Управление XKeen${reset}"
    echo -e "	-start		${italic}Запуск${reset}"
    echo -e "	-stop		${italic}Остановка${reset}"
    echo -e "	-restart	${italic}Перезапуск${reset}"
    echo -e "	-status		${italic}Статус работы${reset}"
    echo -e "	-dscp		${italic}Статус маршрутизации по DSCP-меткам${reset}"
    echo -e "	-tp		${italic}Порты, шлюз и протокол ядра проксирования${reset}"
    echo -e "	-auto		${italic}Включить | Отключить автозапуск XKeen${reset}"
    echo -e "	-di		${italic}Время ожидания инициализации роутера перед началом запуска XKeen${reset}"
    echo -e "	-d		${italic}Время ожидания успешного запуска XKeen${reset}"
    echo -e "	-fd		${italic}Включить | Отключить контроль файловых дескрипторов ядра проксирования${reset}"
    echo -e "	-cfd		${italic}Проверить количество файловых дескрипторов, открытых ядром проксирования${reset}"
    echo -e "	-diag		${italic}Выполнить диагностику XKeen${reset}"
    echo -e "	-exclude-stat	${italic}Счётчики правил и наборов исключений${reset}"
    echo -e "	-exclude-check	${italic}Проверить IP по IPSet-исключениям (dst [src])${reset}"
    echo -e "	-channel	${italic}Переключить канал получения обновлений XKeen (Stable/Dev версия)${reset}"
    echo -e "	-xtest		${italic}Проверить конфигурацию Xray на ошибки${reset}"
    echo -e "	-mtest		${italic}Проверить конфигурацию Mihomo на ошибки${reset}"
    echo -e "	-sb		${italic}Балансировка по фактической скорости (on | off | status | list | auto | next | prev | N)${reset}"
    echo -e "	-xray		${italic}Переключить XKeen на ядро Xray${reset}"
    echo -e "	-mihomo		${italic}Переключить XKeen на ядро Mihomo${reset}"
    echo -e "	-ipv6		${italic}Включить | Отключить протокол IPv6 в KeeneticOS${reset}"
    echo -e "	-dns		${italic}Включить | Отключить перенаправление DNS в прокси${reset}"
    echo -e "	-pr		${italic}Включить | Отключить проксирование трафика Entware через Xray/Mihomo${reset}"
    echo -e "	-pbr		${italic}Strict PBR-проверка mark / routing-mark для Xray/Mihomo: on | off | status | codes${reset}"
    echo -e "	-killswitch	${italic}Блокировать трафик policy xkeen при аварии ядра: on | off | status${reset}"
    echo -e "	-startvb	${italic}Включить | Отключить вывод информации при старте XKeen${reset}"
    echo -e "	-extmsg		${italic}Включить | Отключить расширенные сообщения при запуске XKeen${reset}"
    echo -e "	-cbk		${italic}Включить | Отключить резервное копирование XKeen при обновлении${reset}"
    echo -e "	-aghfix		${italic}Включить | Отключить отображение клиентов XKeen под своими IP в журнале AdGuard Home${reset}"
    echo
    echo -e "  ${light_blue}Информация${reset}"
    echo -e "	-about		${italic}О программе${reset}"
    echo -e "	-ad		${italic}Поддержать разработчиков${reset}"
    echo -e "	-af		${italic}Обратная связь${reset}"
    echo -e "	-v		${italic}Версия XKeen и ядра проксирования${reset}"
}

# Информация о способах угостить разработчиков вкусным кофе
author_donate() {
    echo
    echo "  Выберите удобный для Вас способ:"
    echo
    echo -e "  Поддержать автора оригинального XKeen (${green}Skrill0${reset})"
    echo "     1. Т-Банк"
    echo "     2. DonationAlerts/ЮMoney"
    echo "     3. Crypto"
    echo
    echo -e "  Поддержать разработчика форка XKeen (${green}jameszero${reset})"
    echo "     4. Карта МИР"
    echo "     5. CloudTips/ЮMoney"
    echo "     6. Crypto"
    echo
    echo "     0. Отмена"
    echo

    while true; do
        # Без TTY (cron, ssh без -t) read получает EOF: код возврата ненулевой,
        # choice остаётся пустым, попадает в ветку * — while true крутится
        # без блокировки на read, CPU-spin. Трактуем EOF как явный ввод 0.
        read -r -p "  Ваш выбор: " choice || choice=0
        case "$choice" in
            1)
                echo
                echo -e "  ${yellow}Прямая ссылка${reset}"
                echo "     https://www.tbank.ru/rm/krasilnikova.alina18/G4Z9433893"
                echo
                echo -e "  ${yellow}Номер карты${reset}"
                echo "     2200 7008 8716 3128"
                echo
                return 0
                ;;
            2)
                echo
                echo -e "  ${yellow}Прямая ссылка DonationAlerts${reset}"
                echo "     https://www.donationalerts.com/r/skrill0"
                echo
                echo -e "  ${yellow}Прямая ссылка ЮMoney${reset}"
                echo "     https://yoomoney.ru/to/410018052017678"
                echo
                echo -e "  ${yellow}Номер ЮMoney-кошелька${reset}"
                echo "     4100 1805 201 7678"
                echo
                return 0
                ;;
            3)
                echo
                echo -e "  ${yellow}USDT${reset}, TRC20"
                echo "     tsc6emx5khk4cpyfkwj7dusybokravxs3m"
                echo
                echo -e "  ${yellow}USDT${reset}, ERC20 и BEP20"
                echo "     0x4a0369a762e3a23cc08f0bbbf39e169a647a5661"
                echo
                echo -e "  ${light_blue}Уточните актуальность крипто-адресов перед переводом${reset}"
                echo
                return 0
                ;;
            4)
                echo
                echo -e "  ${yellow}Карта МИР${reset} ЮMoney"
                echo "     2204 1201 2976 4110"
                echo
                return 0
                ;;
            5)
                echo
                echo -e "  ${yellow}Прямая ссылка CloudTips${reset}"
                echo "     https://pay.cloudtips.ru/p/7edb30ec"
                echo
                echo -e "  ${yellow}Прямая ссылка ЮMoney${reset}"
                echo "     https://yoomoney.ru/to/41001350776240"
                echo
                echo -e "  ${yellow}Номер ЮMoney-кошелька${reset}"
                echo "     4100 1350 7762 40"
                echo
                return 0
                ;;
            6)
                echo
                echo -e "  ${yellow}USDT${reset}, TRC20"
                echo "     TQhy1LbuGe3Bz7EVrDYn67ZFLDjDBa2VNX"
                echo
                echo -e "  ${light_blue}Уточните актуальность крипто-адреса перед переводом${reset}"
                echo
                return 0
                ;;
            0)
                echo
                echo -e "  ${yellow}Спасибо${reset}, что ознакомились с возможностью поддержать разработчиков"
                echo
                return 0
                ;;
            *)
                echo -e "  ${red}Некорректный ввод${reset}"
                ;;
        esac
    done
}

# Обратная связь с разработчиками
author_feedback() {
    echo
    echo -e "  ${green}Контакты разработчиков${reset}"
    echo
    echo -e "  ${light_blue}Автор оригинального XKeen${reset}:"
    echo -e "  ${yellow}Профиль на форуме keenetic${reset}:"
    echo "     https://forum.keenetic.ru/profile/73583-skrill0"
    echo -e "  ${yellow}e-mail${reset}:"
    echo "     alinajoeyone@gmail.com"
    echo -e "  ${yellow}telegram${reset}:"
    echo "     @Skrill_zerro"
    echo -e "  ${yellow}telegram помощника${reset}:"
    echo "     @skride"
    echo
    echo -e "  ${light_blue}Разработчик форка XKeen${reset}:"
    echo -e "  ${yellow}Профиль на форуме keenetic${reset}:"
    echo "     https://forum.keenetic.ru/profile/20945-jameszero"
    echo -e "  ${yellow}e-mail${reset}:"
    echo "     admin@jameszero.net"
    echo -e "  ${yellow}telegram${reset}:"
    echo "     @jameszero"
    echo -e "  ${yellow}сайт${reset}:"
    echo "     https://jameszero.net"
    echo -e "  ${yellow}GitHub${reset}:"
    echo "     https://github.com/jameszeroX"
    echo
    echo -e "  Предоставленные выше контакты предназначены ${green}для личной переписки${reset}, а ${red}не для консультаций${reset}"
    echo "  Возникающие вопросы по XKeen задавайте в телеграм-чате https://t.me/+8Cvh7oVf6cE0MWRi"
}
