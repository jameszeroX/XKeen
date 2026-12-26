# Загрузка с per-call mirror-fallback'ом.
#
# Заменяет паттерн "test_github -> один gh_proxy на сессию -> один curl
# без fallback'а". Старый flow ломается когда выбранный mirror транзиентно
# падает между test_github и фактической загрузкой: curl получает 5xx или
# таймаут, caller тихо return 1, geo-файлы устаревают.
#
# fetch_with_mirrors пробует префиксы по очереди (gh_proxy_user
# exclusive, иначе direct + gh_proxy1 + gh_proxy2), кэширует удачный
# выбор на TTL_SEC, валидирует ответ (HTTP-код + min-size + HTML-stub
# detect). После неудачного вызова caller может прочитать причину из
# глобальных переменных _last_error / _last_size (для fetch) и
# _last_http (для probe), чтобы напечатать осмысленное сообщение.

# Кэш лежит в защищённой root-only rundir (см. _xkeen_secure_rundir в
# 01_info_common.sh), а не по предсказуемому пути в мировом /tmp: иначе
# локальный атакующий может подложить future-dated запись со своим URL и
# подменить источник всех загрузок бинарников. При сбое хелпера
# _mirror_cache остаётся пустым, а не мусорным путём вроде "/mirror_cache".
_mirror_cache_dir="$(_xkeen_secure_rundir)" || _mirror_cache_dir=""
_mirror_cache="${_mirror_cache_dir:+$_mirror_cache_dir/mirror_cache}"
_mirror_ttl=60
_DIRECT_TOKEN="__direct__"

# Чтение закэшированного префикса. stdout = префикс ("" для direct),
# rc = 0 если кэш свежий, 1 если просрочен/garbage/отсутствует.
_mirror_cache_read() {
    [ -r "$_mirror_cache" ] || return 1
    _cache_ts=""
    _cache_pfx=""
    IFS=' ' read -r _cache_ts _cache_pfx < "$_mirror_cache" 2>/dev/null || return 1
    case "$_cache_ts" in
        ''|*[!0-9]*) return 1 ;;
    esac
    _cache_now=$(date +%s 2>/dev/null) || return 1
    [ "$_cache_ts" -le "$_cache_now" ] || return 1
    [ $((_cache_now - _cache_ts)) -lt "$_mirror_ttl" ] || return 1
    [ "$_cache_pfx" = "$_DIRECT_TOKEN" ] && _cache_pfx=""
    printf '%s' "$_cache_pfx"
    return 0
}

# Сохранение удачного префикса в кэш. $1 = "" для direct, иначе url.
_mirror_cache_write() {
    _w_pfx="$1"
    [ -z "$_w_pfx" ] && _w_pfx="$_DIRECT_TOKEN"
    printf '%s %s\n' "$(date +%s)" "$_w_pfx" > "$_mirror_cache" 2>/dev/null
}

# Список префиксов для попыток, по одному на строку, в порядке приоритета.
# Используется token __direct__ для direct GitHub (пустая строка ломала
# бы heredoc-итерацию).
_mirror_order() {
    if [ -n "$gh_proxy_user" ]; then
        printf '%s\n' "${gh_proxy_user%/}"
        return
    fi
    _order_cached_set=0
    if _order_cached=$(_mirror_cache_read); then
        _order_cached_set=1
        printf '%s\n' "${_order_cached:-$_DIRECT_TOKEN}"
    fi
    # direct и дефолтные mirror'ы, пропуская тот что уже в кэше
    if [ "$_order_cached_set" = "0" ] || [ -n "$_order_cached" ]; then
        printf '%s\n' "$_DIRECT_TOKEN"
    fi
    if [ -n "$gh_proxy1" ] && [ "$_order_cached" != "${gh_proxy1%/}" ]; then
        printf '%s\n' "${gh_proxy1%/}"
    fi
    if [ -n "$gh_proxy2" ] && [ "$_order_cached" != "${gh_proxy2%/}" ]; then
        printf '%s\n' "${gh_proxy2%/}"
    fi
}

# Дефолтный валидатор для скачанного файла.
# HTML-stub detect: cloudflare challenge, jsdelivr "429: Too Many
# Requests", proxy-error 404-page под HTTP 200. Маркеры якорные (^...)
# чтобы не словить false-positive на байтах в gzip/zip/ELF метадате.
_validate_default() {
    _v_f="$1"
    _v_min="${2:-0}"
    _last_error=""
    _last_size=0
    if [ ! -s "$_v_f" ]; then
        _last_error="curl_failed"
        return 1
    fi
    _last_size=$(wc -c < "$_v_f" 2>/dev/null | tr -d ' ')
    if [ -n "$_v_min" ] && [ "$_v_min" -gt 0 ] 2>/dev/null \
       && [ -n "$_last_size" ] && [ "$_last_size" -lt "$_v_min" ] 2>/dev/null; then
        _last_error="size"
        return 1
    fi
    if head -c 100 "$_v_f" 2>/dev/null | grep -iqE '^(<!doctype|<html|<head|<body|404|error|not found)'; then
        _last_error="html_stub"
        return 1
    fi
    return 0
}

# fetch_with_mirrors <url> <dest> [min_size] [validator]
#
# Качает <url> в <dest> через цепочку префиксов, валидирует.
# Атомарная замена: запись в "${dest}.tmp.$$" + mv.
#
# Возврат: 0 на успех, 1 на полный провал (все попытки failed/invalid).
# При rc != 0: _last_error содержит причину последней неудачи
# (curl_failed / size / html_stub), _last_size содержит размер файла
# при size-fail.  При успехе _last_download_mirror содержит использованный
# префикс (пустая строка для direct GitHub).
fetch_with_mirrors() {
    _fwm_url="$1"
    _fwm_dest="$2"
    _fwm_min="${3:-0}"
    _fwm_validator="${4:-_validate_default}"
    _fwm_tmp="${_fwm_dest}.tmp.$$"
    _fwm_winner=""
    _last_error=""
    _last_size=0
    _last_download_mirror=""

    rm -f "$_fwm_tmp"
    _fwm_orders=$(_mirror_order)
    while IFS= read -r _fwm_prefix; do
        [ "$_fwm_prefix" = "$_DIRECT_TOKEN" ] && _fwm_prefix=""
        if [ -n "$_fwm_prefix" ]; then
            _fwm_fetch="$_fwm_prefix/$_fwm_url"
        else
            _fwm_fetch="$_fwm_url"
        fi
        if curl_with_timeout -fL -o "$_fwm_tmp" "$_fwm_fetch"; then
            if "$_fwm_validator" "$_fwm_tmp" "$_fwm_min"; then
                _fwm_winner="$_fwm_prefix"
                break
            fi
        else
            _last_error="curl_failed"
        fi
        rm -f "$_fwm_tmp"
    done <<EOF
$_fwm_orders
EOF

    if [ -f "$_fwm_tmp" ]; then
        mv -f "$_fwm_tmp" "$_fwm_dest" || { rm -f "$_fwm_tmp"; return 1; }
        _mirror_cache_write "$_fwm_winner"
        _last_download_mirror="$_fwm_winner"
        _last_error=""
        return 0
    fi
    return 1
}

# probe_with_mirrors <url>
#
# HEAD-probe (с fallback на range-byte для mirror'ов которые не разрешают
# HEAD и отдают 405). Используется в xray/mihomo downloader'ах для
# быстрой проверки "существует ли такая версия" перед полной загрузкой.
#
# Возврат: 0 на 2xx; 2 если все попытки получили 4xx (definitive miss,
# например пользователь ввёл неверную версию); 1 на прочие транзиентные
# ошибки. _last_http содержит HTTP-код последней значимой попытки (для
# error сообщений caller'а), _last_curl_rc содержит exit-код curl
# последней попытки (28 = таймаут, остальные см. man curl).
probe_with_mirrors() {
    _pwm_url="$1"
    _pwm_attempts=0
    _pwm_fail_4xx=0
    _last_http=""
    _last_curl_rc=0

    _pwm_orders=$(_mirror_order)
    while IFS= read -r _pwm_prefix; do
        [ "$_pwm_prefix" = "$_DIRECT_TOKEN" ] && _pwm_prefix=""
        if [ -n "$_pwm_prefix" ]; then
            _pwm_probe="$_pwm_prefix/$_pwm_url"
        else
            _pwm_probe="$_pwm_url"
        fi
        _pwm_attempts=$((_pwm_attempts + 1))
        _pwm_code=$(curl_with_timeout -I -s -L -w '%{http_code}' -o /dev/null "$_pwm_probe" 2>/dev/null)
        _last_curl_rc=$?
        if [ "$_pwm_code" = "405" ]; then
            _pwm_code=$(curl_with_timeout -s -L -r 0-0 -w '%{http_code}' -o /dev/null "$_pwm_probe" 2>/dev/null)
            _last_curl_rc=$?
        fi
        _last_http="$_pwm_code"
        case "$_pwm_code" in
            2[0-9][0-9])
                [ "$_last_curl_rc" -eq 0 ] 2>/dev/null || continue
                _mirror_cache_write "$_pwm_prefix"
                return 0
                ;;
            40[0-9])
                [ "$_last_curl_rc" -eq 0 ] && _pwm_fail_4xx=$((_pwm_fail_4xx + 1))
                ;;
        esac
    done <<EOF
$_pwm_orders
EOF

    [ "$_pwm_attempts" -gt 0 ] && [ "$_pwm_fail_4xx" = "$_pwm_attempts" ] && return 2
    return 1
}

# Путь кэш-файла со списком релизов GitHub для repo API URL.
#
# Принимает произвольный API URL репозитория GitHub (список релизов,
# .../releases/tags/VERSION или .../releases/latest) и строит один и тот же
# детерминированный путь для одного репозитория независимо от суффикса —
# fetch_release_tags() и verify_github_sha256() всегда сходятся на одном
# файле. Разные репозитории (xray_api_url, mihomo_api_url) дают разные
# файлы, поэтому один -install прогон (xray затем mihomo) не может
# затереть чужой кэш.
#
# $1 = GitHub API URL. stdout = путь в $tmp_ram, rc = 1 если URL не похож
# на api.github.com/repos/OWNER/REPO/... — кэш в этом случае не используется.
_release_cache_path() {
    _rcp_repo=$(printf '%s' "$1" | \
        sed -n 's#^https://api\.github\.com/repos/\([^/][^/]*\)/\([^/][^/]*\)/releases.*#\1_\2#p')
    [ -n "$_rcp_repo" ] || return 1
    # shellcheck disable=SC2154 # tmp_ram задаётся в 01_info_common.sh, подключаемом раньше
    printf '%s/.xkeen_release_cache_%s' "$tmp_ram" "$_rcp_repo"
}

# Получение списка тегов релизов (GitHub API -> jsDelivr)
fetch_release_tags() {
    api_url="$1"
    jsd_url="$2"
    per_page="$3"

    USE_JSDELIVR=""
    RELEASE_TAGS=""

    # В список попадают только теги вида vX.Y.Z (префикс v необязателен, для jsDelivr его нет).
    # Отсекает rolling-тег Prerelease-Alpha и любые теги с суффиксами (-rc, -beta и т.п.):
    # по ним нельзя собрать URL загрузки. Pre-release с обычным номером версии проходят.
    _frt_tag_re='^v?[0-9]+(\.[0-9]+)*$'

    # Кэш сырого JSON списка релизов (только прямой GitHub API, не
    # jsDelivr) — переиспользуется verify_github_sha256() вместо второго
    # независимого GET-а за digest'ом. Очистка — на стороне вызывающих
    # download_xray/_xray_perform_install/download_mihomo.
    _frt_cache=$(_release_cache_path "$api_url") || _frt_cache=""

    max_attempts=1
    if [ -n "$retries_download" ] && [ "$retries_download" -gt 1 ] 2>/dev/null; then
        max_attempts=$retries_download
    fi
    delay=${retry_delay_download:-2}

    api_attempt=1
    while [ "$api_attempt" -le "$max_attempts" ]; do
        if [ -n "$_frt_cache" ]; then
            # shellcheck disable=SC2154 # tmp_ram задаётся в 01_info_common.sh, подключаемом раньше
            mkdir -p "$tmp_ram" 2>/dev/null
            # Перезаписываем файл целиком на каждой попытке (не дописываем),
            # чтобы после неудачной попытки не остался частичный JSON.
            curl_with_timeout -s "${api_url}?per_page=${per_page}" > "$_frt_cache" 2>/dev/null
            RELEASE_TAGS=$(jq -re 'if type == "array" then .[] | .tag_name else empty end' "$_frt_cache" 2>/dev/null | grep -E "$_frt_tag_re" | head -n 8)
        else
            RELEASE_TAGS=$(curl_with_timeout -s "${api_url}?per_page=${per_page}" 2>/dev/null | jq -re 'if type == "array" then .[] | .tag_name else empty end' 2>/dev/null | grep -E "$_frt_tag_re" | head -n 8)
        fi

        if [ -z "$RELEASE_TAGS" ]; then
            if [ "$api_attempt" -eq 1 ]; then
                echo
                printf "  ${red}Нет доступа${reset} к ${yellow}GitHub API${reset}. Пробуем ${yellow}jsDelivr${reset}...\n"
            fi

            RELEASE_TAGS=$(curl_with_timeout -s "$jsd_url" 2>/dev/null | jq -r '.versions[]' 2>/dev/null | grep -E "$_frt_tag_re" | head -n 8)

            if [ -n "$RELEASE_TAGS" ]; then
                USE_JSDELIVR="true"
                # jsDelivr не публикует digest; если в кэше остался JSON от
                # неудачной попытки прямого API — он не должен быть принят
                # verify_github_sha256() за валидный источник для этой версии.
                [ -n "$_frt_cache" ] && rm -f "$_frt_cache"
                break
            fi
        else
            break
        fi

        if [ "$api_attempt" -lt "$max_attempts" ]; then
            printf "  ${yellow}Повтор через %d сек${reset} (попытка %d из %d)...\n" "$delay" "$((api_attempt + 1))" "$max_attempts"
            sleep "$delay"
        fi

        api_attempt=$((api_attempt + 1))
    done

    if [ -z "$RELEASE_TAGS" ]; then
        echo
        printf "  ${red}Нет доступа${reset} к ${yellow}jsDelivr${reset}\n"
        echo
        printf "  ${red}Ошибка${reset}: Не удалось получить список релизов ни через ${yellow}GitHub API${reset}, ни через ${yellow}jsDelivr${reset}\n  Проверьте соединение с интернетом или повторите позже\n  Если ошибка сохраняется, воспользуйтесь возможностью OffLine установки:\n  https://github.com/jameszeroX/XKeen/wiki/Configuration#offline-установка\n"
        echo
        exit 1
    fi

    if [ "$USE_JSDELIVR" = "true" ]; then
        echo
        printf "  Список релизов получен с использованием ${yellow}jsDelivr${reset}:\n"
    else
        echo
        printf "  Список релизов получен с использованием ${yellow}GitHub API${reset}:\n"
    fi
}

# Универсальная проверка доступности URL
# Аргументы: $1 - URL для проверки, $2 - Имя компонента (для вывода ошибок)
# Возвращает: 0 - доступен, 1 - недоступен
_network_probe() {
    url="$1"
    component="$2"
    
    printf "\n  ${yellow}Проверка${reset} доступности %s...\n" "$component"
    probe_with_mirrors "$url"
    _rc=$?
    
    case "$_rc" in
        0)
            printf "  Файл ${green}доступен${reset}\n"
            return 0
            ;;
        2)
            case "$_last_http" in
                403) printf "  ${red}Доступ запрещен${reset} (403)\n" ;;
                404) printf "  Файл ${red}не найден${reset} (404)\n" ;;
                *)   printf "  ${yellow}Проблема с доступом${reset} (HTTP: %s)\n" "$_last_http" ;;
            esac
            printf "  ${red}Ошибка${reset}: %s недоступен\n" "$component"
            return 1
            ;;
        *)
            if [ "$_last_curl_rc" = "28" ]; then
                printf "  ${red}Таймаут${reset} при проверке\n"
            elif [ "$_last_curl_rc" != "0" ]; then
                printf "  ${red}Ошибка curl (%s)${reset} при проверке\n" "$_last_curl_rc"
            elif [ -n "$_last_http" ] && [ "$_last_http" != "000" ]; then
                printf "  ${yellow}Проблема с доступом${reset} (HTTP: %s)\n" "$_last_http"
            else
                printf "  ${red}Нет соединения${reset}\n"
            fi
            printf "  ${red}Ошибка${reset}: %s недоступен\n" "$component"
            return 1
            ;;
    esac
}

# Универсальный загрузчик файлов с повторными попытками
# Аргументы: $1 - URL, $2 - Путь сохранения, $3 - Имя компонента, $4 - max_attempts, $5 - delay, $6 - min_size (опц.)
# Возвращает: 0 - успешно, 1 - ошибка
_network_download() {
    url="$1"
    target="$2"
    component="$3"
    max_attempts="${4:-1}"
    delay="${5:-2}"
    min_size="${6:-24576}"
    
    attempt=1
    success=1

    while [ "$attempt" -le "$max_attempts" ]; do
        if [ "$max_attempts" -gt 1 ]; then
            printf "  Загрузка %s (Попытка %d из %d)...\n" "$component" "$attempt" "$max_attempts"
        fi

        if fetch_with_mirrors "$url" "$target" "$min_size"; then
            success=0
            break
        fi

        if [ "$attempt" -lt "$max_attempts" ]; then
            printf "  ${yellow}Предупреждение${reset}: Не удалось загрузить %s. Повтор через %d сек...\n" "$component" "$delay"
            sleep "$delay"
        fi
        attempt=$((attempt + 1))
    done

    if [ "$success" -eq 0 ]; then
        return 0
    else
        if [ "$max_attempts" -gt 1 ]; then
            printf "  ${red}Ошибка${reset}: Не удалось загрузить %s после %d попыток\n" "$component" "$max_attempts"
        else
            printf "  ${red}Ошибка${reset}: Не удалось загрузить %s\n" "$component"
        fi
        return 1
    fi
}

# Универсальная проверка SHA-256 для файлов, загруженных из GitHub Release
#
# Reference сначала пробуем достать из кэша списка релизов, оставленного
# предшествующим fetch_release_tags() для того же репозитория (там digest
# уже есть в assets[] — второй GET не нужен). Промах (версия введена
# вручную вне полученного списка, кэша нет/это jsDelivr-путь, либо для
# репозитория вовсе не было fetch_release_tags — self-update, yq) —
# как и раньше, идём напрямую в api.github.com, в обход прокси, через
# который загружался файл. Если прямой доступ к GitHub недоступен,
# используем цепочку прокси через fetch_with_mirrors.
# Гарантия успеха при этом слабее, но это лучше, чем отказ от проверки
#
# $1 = путь к уже скачанному файлу
# $2 = полный URL, с которого он был загружен (нужен для basename -
#      имени ассета и, если $3 не задан)
# $3 = готовый API URL релиза
#      Если задан — используется как есть, без попытки разобрать $2
verify_github_sha256() {
    _vgs_file="$1"
    _vgs_url="$2"
    _vgs_api_url="$3"
    [ "$verify_downloads" = "off" ] && return 0

    _vgs_asset=$(basename "$_vgs_url")

    if [ -z "$_vgs_api_url" ]; then
        _vgs_api_url=$(printf '%s' "$_vgs_url" | \
            sed -n 's#^https://github\.com/\([^/]*\)/\([^/]*\)/releases/download/\([^/]*\)/.*#https://api.github.com/repos/\1/\2/releases/tags/\3#p')
        if [ -z "$_vgs_api_url" ]; then
            _vgs_api_url=$(printf '%s' "$_vgs_url" | \
                sed -n 's#^https://github\.com/\([^/]*\)/\([^/]*\)/releases/latest/download/.*#https://api.github.com/repos/\1/\2/releases/latest#p')
        fi
    fi

    if [ -z "$_vgs_api_url" ]; then
        if [ "$verify_downloads" = "strict" ]; then
            printf "  ${red}Ошибка${reset}: не удалось определить GitHub API URL для проверки контрольной суммы ${light_blue}SHA-256${reset} файла %s\n" "$_vgs_asset"
            return 1
        fi
        printf "  ${yellow}Предупреждение${reset}: не удалось определить GitHub API URL для проверки контрольной суммы ${light_blue}SHA-256${reset} файла %s\n" "$_vgs_asset"
        return 0
    fi

    if ! command -v sha256sum >/dev/null 2>&1; then
        if [ "$verify_downloads" = "strict" ]; then
            printf "  ${red}Ошибка${reset}: sha256sum не установлен; невозможно проверить целостность файла %s\n" "$_vgs_asset"
            return 1
        fi
        printf "  ${yellow}ВНИМАНИЕ${reset}: файл %s установлен БЕЗ проверки целостности (sha256sum не установлен)\n" "$_vgs_asset"
        return 0
    fi

    _vgs_via_mirror=""
    _vgs_expected=""

    # Кэш-попытка: если fetch_release_tags() для этого же репозитория уже
    # сохранил список релизов и версия попадает в этот список — берём
    # digest оттуда, без сетевого запроса.
    _vgs_cache=$(_release_cache_path "$_vgs_api_url") || _vgs_cache=""
    if [ -n "$_vgs_cache" ] && [ -s "$_vgs_cache" ]; then
        _vgs_version=$(printf '%s' "$_vgs_api_url" | sed -n 's#.*/tags/##p')
        if [ -n "$_vgs_version" ]; then
            _vgs_expected=$(jq -r --arg version "$_vgs_version" --arg asset "$_vgs_asset" \
                '.[]? | select(.tag_name == $version) | .assets[]? | select(.name == $asset) | .digest // ""' \
                "$_vgs_cache" 2>/dev/null | head -n 1)
        fi
    fi

    if [ -z "$_vgs_expected" ]; then
        _vgs_ref="${_vgs_file}.sha256ref.$$"
        if curl_with_timeout -fLsS -o "$_vgs_ref" "$_vgs_api_url"; then
            :
        else
            get_user_proxy
            if fetch_with_mirrors "$_vgs_api_url" "$_vgs_ref" 2; then
                _vgs_via_mirror=1
            else
                rm -f "$_vgs_ref"
                if [ "$verify_downloads" = "strict" ]; then
                    printf "  ${red}Ошибка${reset}: GitHub API недоступен ни напрямую, ни через прокси; независимая контрольная сумма ${light_blue}SHA-256${reset} для %s не получена\n" "$_vgs_asset"
                    return 1
                fi
                printf "  ${yellow}ВНИМАНИЕ${reset}: файл %s установлен БЕЗ проверки целостности (GitHub API недоступен ни напрямую, ни через прокси)\n" "$_vgs_asset"
                return 0
            fi
        fi

        # Получаем значение digest
        _vgs_expected=$(jq -r --arg asset "$_vgs_asset" '.assets[]? | select(.name == $asset) | .digest // ""' "$_vgs_ref" 2>/dev/null | head -n 1)
        rm -f "$_vgs_ref"
    fi

    # Удаляем префикс "sha256:" и приводим к нижнему регистру
    case "$_vgs_expected" in
        sha256:*)
            _vgs_expected="${_vgs_expected#sha256:}"
            ;;
    esac
    _vgs_expected=$(printf '%s' "$_vgs_expected" | tr 'A-F' 'a-f')

    # Валидный SHA-256 — ровно 64 шестнадцатеричных символа
    _vgs_valid=""
    case "$_vgs_expected" in
        ''|*[!0-9a-f]*) ;;
        *) [ "${#_vgs_expected}" -eq 64 ] && _vgs_valid=1 ;;
    esac

    if [ -z "$_vgs_valid" ]; then
        if [ "$verify_downloads" = "strict" ]; then
            printf "  ${red}Ошибка${reset}: Контрольная сумма ${light_blue}SHA-256${reset} файла %s не найдена в GitHub API или имеет неверный формат (старый релиз без digest?)\n" "$_vgs_asset"
            return 1
        fi
        printf "  ${yellow}Предупреждение${reset}: Контрольная сумма ${light_blue}SHA-256${reset} файла %s не найдена в GitHub API или имеет неверный формат (старый релиз без digest?)\n" "$_vgs_asset"
        return 0
    fi

    _vgs_actual=$(sha256sum "$_vgs_file" 2>/dev/null | awk '{print $1}' | tr 'A-F' 'a-f')
    if [ "$_vgs_actual" = "$_vgs_expected" ]; then
        if [ -n "$_vgs_via_mirror" ]; then
            printf "  Контрольная сумма ${light_blue}SHA-256${reset} файла %s ${green}проверена${reset} ${yellow}(эталон получен через прокси)${reset}\n" "$_vgs_asset"
        else
            printf "  Контрольная сумма ${light_blue}SHA-256${reset} файла %s ${green}проверена${reset}\n" "$_vgs_asset"
        fi
        return 0
    fi
    printf "  ${red}Ошибка${reset}: Контрольная сумма ${light_blue}SHA-256${reset} файла %s не совпала с ожидаемой\n" "$_vgs_asset"
    # Несовпадение — это не «проверка недоступна», а признак подмены или
    # повреждения файла: в режимах strict и warn файл не принимается.
    # Режим off (явный отказ пользователя от проверки) возвращает 0 выше.
    return 1
}

# Функция для получения ожидаемого размера файла
_get_expected_size() {
    _ges_url="$1"
    _ges_orders=$(_mirror_order)

    while IFS= read -r _ges_prefix; do
        _ges_size=""
        _ges_range_unknown=""
        [ "$_ges_prefix" = "$_DIRECT_TOKEN" ] && _ges_prefix=""
        if [ -n "$_ges_prefix" ]; then
            _ges_probe="${_ges_prefix%/}/$_ges_url"
        else
            _ges_probe="$_ges_url"
        fi

        # Пробуем получить заголовки через HEAD-запрос
        _ges_headers=$(curl_with_timeout -sIL "$_ges_probe" 2>/dev/null | tr -d '\r')
        
        # Получаем HTTP-код последнего ответа (после редиректов)
        _ges_http=$(echo "$_ges_headers" | grep -i '^HTTP/' | tail -n 1 | awk '{print $2}')

        # Если сервер запрещает HEAD (405), делаем GET с range 0-0
        if [ "$_ges_http" = "405" ]; then
            _ges_headers=$(curl_with_timeout -sL -r 0-0 -D - "$_ges_probe" -o /dev/null 2>/dev/null | tr -d '\r')
            _ges_http=$(echo "$_ges_headers" | grep -i '^HTTP/' | tail -n 1 | awk '{print $2}')
            # Проверяем, что range-запрос успешен (206 Partial Content или 200 OK)
            if [ -z "$_ges_http" ] || { [ "$_ges_http" != "206" ] && [ "$_ges_http" != "200" ]; }; then
                continue  # range-запрос не удался, пробуем следующий mirror
            fi
            if [ "$_ges_http" = "206" ]; then
                _ges_range_total=$(echo "$_ges_headers" | awk '
                    tolower($1) == "content-range:" {
                        total = $0
                        sub(".*/", "", total)
                    }
                    END { print total }
                ')
                case "$_ges_range_total" in
                    '*') _ges_range_unknown=1 ;;
                    ''|*[!0-9]*) _ges_range_unknown=1 ;;
                    *) _ges_size="$_ges_range_total" ;;
                esac
            fi
        fi

        # Проверяем, что ответ успешный (2xx)
        if [ -n "$_ges_http" ] && [ "$_ges_http" -ge 200 ] 2>/dev/null && [ "$_ges_http" -lt 300 ] 2>/dev/null; then
            # Вытаскиваем Content-Length только из финального HTTP-ответа (после редиректов)
            _ges_last_block=$(printf '%s\n' "$_ges_headers" | awk '/^[Hh][Tt][Tt][Pp]\//{buf=""} {buf=buf $0 "\n"} END{printf "%s", buf}')
            [ -n "$_ges_size" ] || [ -n "$_ges_range_unknown" ] || \
                _ges_size=$(printf '%s\n' "$_ges_last_block" | grep -i '^Content-Length:' | tail -n 1 | awk '{print $2}')

            # Проверяем, что получено валидное число больше нуля
            if [ -n "$_ges_size" ] && [ "$_ges_size" -eq "$_ges_size" ] 2>/dev/null && [ "$_ges_size" -gt 0 ]; then
                _mirror_cache_write "$_ges_prefix"
                echo "$_ges_size"
                return 0
            fi
        fi

    done <<EOF
$_ges_orders
EOF

    return 1
}

# Функция для проверки размера загруженного файла
_validate_file_with_size() {
    file="$1"
    expected_size="$2"

    # Сначала проверяем через стандартный валидатор
    if ! _validate_default "$file"; then
        return 1
    fi

    # Затем проверяем размер, если он ожидается
    if [ -n "$expected_size" ] && [ "$expected_size" -gt 0 ] 2>/dev/null; then
        actual_size=$(wc -c < "$file" 2>/dev/null | tr -d ' ')
        if [ -n "$actual_size" ] && [ "$actual_size" -ne "$expected_size" ]; then
            _last_error="size_mismatch"
            _last_size="$actual_size"
            rm -f "$_mirror_cache"
            return 1
        fi
    fi

    return 0
}


# Цикл загрузки с повторами и валидацией
_download_and_validate_loop() {
    url="$1"
    tmp_file="$2"
    expected_size="$3"
    validator_name="$4"
    display_name="$5"

    # Если переменная retries_download не задана, используем одну попытку
    max_attempts=1
    if [ -n "$retries_download" ] && [ "$retries_download" -gt 1 ] 2>/dev/null; then
        max_attempts=$retries_download
    fi
    delay=${retry_delay_download:-2}

    attempt=1
    while [ "$attempt" -le "$max_attempts" ]; do
        # Выводим инфо о попытках только если их больше одной
        if [ "$max_attempts" -gt 1 ]; then
            printf "  Загрузка %s (Попытка %d из %d)...\n" "$display_name" "$attempt" "$max_attempts"
        else
            printf "  Загрузка %s...\n" "$display_name"
        fi

        # Вызываем fetch_with_mirrors (с валидатором или без)
        _dav_min=24576
        if [ -n "$expected_size" ] && [ "$expected_size" -gt 0 ] 2>/dev/null && [ "$expected_size" -lt "$_dav_min" ]; then
            _dav_min="$expected_size"
        fi
        if [ -n "$validator_name" ]; then
            fetch_with_mirrors "$url" "$tmp_file" "$_dav_min" "$validator_name"
            _fetch_result=$?
        else
            fetch_with_mirrors "$url" "$tmp_file" "$_dav_min"
            _fetch_result=$?
        fi

        if [ "$_fetch_result" -eq 0 ]; then
            # Размер проверяем (и сообщаем об этом) только если он известен
            _size_known=""
            if [ -n "$expected_size" ] && [ "$expected_size" -gt 0 ] 2>/dev/null; then
                _size_known=1
                printf "  Проверка размера %s...\n" "$display_name"
            fi
            if _validate_file_with_size "$tmp_file" "$expected_size"; then
                # Успешно - перемещаем файл на место
                [ -n "$_size_known" ] && \
                    printf "  ${green}✔ OK${reset} - Размер файла совпал с ожидаемым\n"
                return 0
            else
                # Проверка не прошла
                case "$_last_error" in
                    size_mismatch)
                        printf "  ${red}Ошибка${reset}: Размер загруженного файла (%s байт) не соответствует ожидаемому (%s байт)\n" "$_last_size" "$expected_size"
                        printf "  Файл повреждён или загружен не полностью. Повторная попытка...\n"
                        ;;
                    *)
                        printf "  ${red}Ошибка${reset}: %s\n" "$_last_error"
                        ;;
                esac
                rm -f "$tmp_file"
            fi
        fi

        # Если попытка сорвалась и она НЕ последняя — ждем и повторяем
        if [ "$attempt" -lt "$max_attempts" ]; then
            printf "  ${yellow}Предупреждение${reset}: Попытка %d не удалась. Повтор через %d сек...\n" "$attempt" "$delay"
            sleep "$delay"
        fi
        attempt=$((attempt + 1))
    done
    return 1
}
