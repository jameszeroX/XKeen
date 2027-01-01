# Ядро балансировки по фактической скорости.
#
# Замер идёт через probe http-proxy inbound Xray и временное routing-правило,
# добавляемое в рантайм (adrules) — трафик curl уходит через КОНКРЕТНЫЙ
# outbound, боевой роутинг не трогается. Выбор применяется через
# RoutingService.OverrideBalancerTarget (bo) — без перезаписи конфига и без
# рестарта. Оба механизма проверены на живом роутере (Xray 26.6.27).

# Запись строки в лог замеров с меткой времени. Лог усечён до последних строк
# отдельно (sb_log_trim), чтобы не расти без предела на tmpfs.
sb_log_lock_acquire() {
    local lockdir pid current misses=0
    [ -n "$sb_log_file" ] || return 1
    lockdir="${sb_log_file}.lock.d"
    while ! mkdir "$lockdir" 2>/dev/null; do
        # Каталога нет: либо владелец снял замок сразу после нашего mkdir
        # (повторяем), либо создать его нельзя вовсе (сдаёмся после 5 попыток).
        if [ ! -d "$lockdir" ]; then
            misses=$((misses + 1))
            [ "$misses" -lt 5 ] || return 1
            continue
        fi
        misses=0
        pid=$(cat "$lockdir/pid" 2>/dev/null)
        if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
            sleep 1
            continue
        fi
        [ -n "$pid" ] || sleep 1
        current=$(cat "$lockdir/pid" 2>/dev/null)
        [ "$current" = "$pid" ] || continue
        rm -rf "$lockdir" 2>/dev/null || return 1
    done
    if ! printf '%s\n' "$$" > "$lockdir/pid" 2>/dev/null; then
        rm -rf "$lockdir" 2>/dev/null
        return 1
    fi
    return 0
}

sb_log_lock_release() {
    [ -n "$sb_log_file" ] && rm -rf "${sb_log_file}.lock.d" 2>/dev/null
}

sb_log() {
    [ "$sb_log_enabled" = "false" ] && return 0
    [ -n "$sb_log_file" ] || return 0
    local rc
    sb_log_lock_acquire || return 1
    printf '%s  %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$1" >> "$sb_log_file" 2>/dev/null
    rc=$?
    sb_log_lock_release
    return "$rc"
}

# Оставить в логе только последние 200 строк.
sb_log_trim() {
    [ -f "$sb_log_file" ] || return 0
    local tmp rc
    sb_log_lock_acquire || return 1
    tmp="${sb_log_file}.tmp.$$"
    if tail -n 200 "$sb_log_file" > "$tmp" 2>/dev/null \
        && mv -f "$tmp" "$sb_log_file" 2>/dev/null; then
        rc=0
    else
        rm -f "$tmp" 2>/dev/null
        rc=1
    fi
    sb_log_lock_release
    return "$rc"
}

# Список нод балансировщика: outbound-теги, попадающие под его selector.
# Xray сопоставляет каждый selector с НАЧАЛОМ тега (префикс, а не подстрока:
# selector "a" берёт "a" и "ab", но не "ba"), поэтому здесь тоже префикс —
# иначе в замер и в bo попали бы ноды, которых нет в пуле балансировщика.
# Служебные outbound'ы (protocol freedom/blackhole/dns/loopback: direct, block,
# dns-out и т.п.) в список не попадают, даже если подпадают под selector.
# Результат — в глобальную sb_nodes (через субшелл вернуть нельзя), по ОДНОМУ
# тегу на строку: тег и selector могут содержать пробелы ("proxy DE Frankfurt"),
# поэтому пробел разделителем быть не может. Сопоставление целиком делает jq
# (startswith — префикс): никаких `for x in $var` (режет по пробелам
# и раскрывает glob-символы) и вложенных heredoc-циклов, поведение которых
# заметно разнится между реализациями ash.
# Возврат 1, если балансировщик или ноды не найдены.
sb_node_list() {
    sb_nodes=""
    [ -f "$sb_routing_file" ] || return 1
    [ -f "$sb_outbounds_file" ] || return 1

    local sels
    # selector'ы нужного балансировщика одним JSON-массивом
    sels=$(strip_json_comments "$sb_routing_file" \
        | jq -c --arg b "$sb_balancer" \
            '[.routing.balancers[]? | select(.tag==$b) | .selector[]? | select(type=="string")]' 2>/dev/null)
    [ -n "$sels" ] && [ "$sels" != "[]" ] || return 1

    # теги outbound'ов, НАЧИНАЮЩИЕСЯ с любого из selector'ов, — по строке на тег
    sb_nodes=$(strip_json_comments "$sb_outbounds_file" \
        | jq -r --argjson s "$sels" \
            '.outbounds[]? | select((.protocol // "") | IN("freedom","blackhole","dns","loopback") | not)
             | .tag // empty | select(type=="string")
             | select(. as $t | any($s[]; . as $x | $t | startswith($x)))' 2>/dev/null)

    [ -n "$sb_nodes" ]
}

# Замер одной ноды. Печатает "КБ/с КОД" одной строкой: скорость (0 при отказе)
# и код завершения — HTTP-код curl либо "adrules", если не удалось выставить
# правило. Оба значения идут через stdout, а не через глобаль: вызов через
# $() — субшелл, и присваивание глобали из него не пережило бы возврат.
# Целое, а не дробь: гистерезис считается целочисленной арифметикой sh.
# curl здесь прямой, а не curl_with_timeout: нужны -x (proxy) и -w (подсчёт
# байт), которых обёртка не даёт. Правило снимается всегда — и до, и после,
# чтобы прошлый замер не протёк в боевой роутинг.
#
# Размер test_url важен: endpoint Cloudflare __down отдаёт 403 на запрос
# больше ~50 МБ, поэтому по умолчанию берётся 10 МБ. Для окна замера этого
# достаточно — медленная нода за max_time его не докачает, а быстрая
# докачает, и в обоих случаях size/time даёт скорость.
sb_measure_node() {
    local node size time code
    node="$1"
    # sb_rule_tmp не объявлена в local: как и sb_rule_tag, она обычная
    # переопределяемая переменная (см. spec/test_balancer.sh). Дефолт здесь,
    # а не в 01_info_variable.sh: _xkeen_secure_rundir определена в
    # 01_info_common.sh, который сорсится позже переменных, и путь не должен
    # быть предсказуемым файлом прямо в общем /opt/tmp (в отличие от
    # ktmp_dir/xtmp_dir/mtmp_dir, это уже подкаталоги). ${:-} гарантирует,
    # что подстановка не вычисляется, если sb_rule_tmp уже задана снаружи.
    sb_rule_tmp="${sb_rule_tmp:-$(_xkeen_secure_rundir)/sb_probe_rule.json.$$}"

    # без "type": "field" — поле deprecated с xray-core v1.8.10 и правилу не нужно
    # JSON собирается через jq, а не printf: тег может содержать пробелы,
    # кавычки и бэкслеши, которые в строке printf сломали бы JSON.
    if ! jq -nc --arg rt "$sb_rule_tag" --arg it "$sb_probe_intag" --arg ot "$node" \
        '{routing:{rules:[{ruleTag:$rt,inboundTag:[$it],outboundTag:$ot}]}}' \
        > "$sb_rule_tmp" 2>/dev/null; then
        rm -f "$sb_rule_tmp" 2>/dev/null
        echo "0 prepare"; return 1
    fi
    if ! jq -e --arg rt "$sb_rule_tag" --arg it "$sb_probe_intag" --arg ot "$node" \
        'type == "object" and (.routing | type == "object")
         and (.routing.rules | type == "array" and length == 1)
         and (.routing.rules[0] | type == "object" and .ruleTag == $rt
              and .inboundTag == [$it] and .outboundTag == $ot)' \
        "$sb_rule_tmp" >/dev/null 2>&1; then
        rm -f "$sb_rule_tmp" 2>/dev/null
        echo "0 prepare"; return 1
    fi

    xray api rmrules -s "$sb_api_addr" "$sb_rule_tag" >/dev/null 2>&1
    trap 'xray api rmrules -s "$sb_api_addr" "$sb_rule_tag" >/dev/null 2>&1; rm -f "$sb_rule_tmp" 2>/dev/null; exit 130' INT TERM
    if ! xray api adrules -s "$sb_api_addr" -append "$sb_rule_tmp" >/dev/null 2>&1; then
        trap - INT TERM
        rm -f "$sb_rule_tmp" 2>/dev/null
        echo "0 adrules"; return 1
    fi

    # curl печатает -w всегда, даже при отказе (код 000, размер 0) и при
    # таймауте (частичный размер, реальный код) — фолбэк ||echo не нужен и
    # вреден: у -w нет завершающего пробела, и приписанное "0 0 000" слиплось
    # бы с кодом ("200"+"0 0 000" -> "2000"), ломая разбор для медленных нод,
    # которые не докачивают файл за max_time.
    # разбиение по пробелам здесь намеренное: -w печатает три поля через пробел
    # shellcheck disable=SC2046
    set -- $(curl -x "http://$sb_probe_addr" -o /dev/null -sS \
        --max-time "$sb_maxtime" -w '%{size_download} %{time_total} %{http_code}' \
        "$sb_test_url" 2>/dev/null)
    size="${1:-0}"; time="${2:-0}"; code="${3:-000}"

    if ! xray api rmrules -s "$sb_api_addr" "$sb_rule_tag" >/dev/null 2>&1; then
        trap - INT TERM
        rm -f "$sb_rule_tmp" 2>/dev/null
        echo "0 rmrules"; return 2
    fi
    trap - INT TERM
    rm -f "$sb_rule_tmp" 2>/dev/null

    # curl при таймауте (max_time) выходит с ошибкой, но код и объём уже отдал:
    # частичная загрузка с кодом 200 — валидный замер сустейнед-скорости.
    [ "$code" = "200" ] || { echo "0 $code"; return 1; }
    echo "$size $time" | awk '{ if ($2 > 0) printf "%d %s", $1 / $2 / 1024, "200"; else print "0 200" }'
}

# Закреплённая вручную нода: тег в sb_pin_file (одна строка). Пусто — не закреплена.
sb_pin_get() {
    [ -s "$sb_pin_file" ] || return 0
    head -n 1 "$sb_pin_file" 2>/dev/null
}

sb_pin_set() {
    mkdir -p "$(dirname "$sb_pin_file")" 2>/dev/null
    printf '%s\n' "$1" > "$sb_pin_file" 2>/dev/null
}

sb_pin_clear() {
    rm -f "$sb_pin_file" 2>/dev/null
}

# Блокировка от двойных нажатий кнопки: второй запуск, пока идёт первый,
# иначе прочитал бы ту же текущую ноду и «съел» нажатие. mkdir атомарен;
# в каталоге лежит pid владельца, чтобы переживший kill замок не залип.
sb_lock_acquire() {
    local d pid
    d="$sb_pin_file.lock"
    mkdir -p "$(dirname "$d")" 2>/dev/null || return 2
    if mkdir "$d" 2>/dev/null; then
        echo $$ > "$d/pid" 2>/dev/null && return 0
        rm -rf "$d" 2>/dev/null
        return 2
    fi
    pid=$(cat "$d/pid" 2>/dev/null)
    [ -n "$pid" ] || { sleep 1; pid=$(cat "$d/pid" 2>/dev/null); }
    if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then return 1; fi
    rm -rf "$d"
    mkdir "$d" 2>/dev/null || return 1
    if ! echo $$ > "$d/pid" 2>/dev/null; then
        rm -rf "$d" 2>/dev/null
        return 2
    fi
    return 0
}

sb_lock_release() {
    rm -rf "$sb_pin_file.lock" 2>/dev/null
}

sb_lock_acquire_wait() {
    local _rc _tries=0
    while :; do
        sb_lock_acquire
        _rc=$?
        [ "$_rc" -eq 0 ] && return 0
        if [ "$_rc" -eq 2 ]; then
            echo "  Не удалось создать замок балансировки" >&2
            return 1
        fi
        # Замер всех нод идёт долго: ждём его, но не бесконечно.
        [ "$_tries" -eq 0 ] && echo "  Идёт замер, ожидание завершения..." >&2
        _tries=$((_tries + 1))
        if [ "$_tries" -ge 600 ]; then
            echo "  Замок балансировки не освободился, команда не выполнена" >&2
            return 1
        fi
        sleep 1
    done
}

# Текущая ЭФФЕКТИВНАЯ нода балансировщика. bi печатает две секции:
#   - Selecting Override:   форс через bo (реально активная нода)
#   - Selects:              выбор leastPing (что было бы без override)
# Приоритет у Override: после bo трафик идёт через форсированную ноду, а не через
# leastPing-выбор — иначе статус показывал бы не ту ноду, что реально работает.
# Формат обеих секций — "    N   <тег>"; пусто в Override означает, что override
# не выставлен, тогда берём Selects. Пусто на выходе — если не удалось определить.
sb_current_target() {
    # Тег — всё после первого поля (индекса) до конца строки, а не $2: тег
    # с пробелом занимает несколько полей.
    xray api bi -s "$sb_api_addr" "$sb_balancer" 2>/dev/null | awk -v mode="${1:-current}" '
        function tag(   t) {
            t = $0
            sub(/^[ \t]*[^ \t]+[ \t]+/, "", t)
            sub(/[ \t\r]+$/, "", t)
            return t
        }
        /Selecting Override:/ { sec = "ov";  next }
        /Selects:/            { sec = "sel"; next }
        sec == "ov"  && NF >= 2 && ov  == "" { ov  = tag() }
        sec == "sel" && NF >= 2 && sel == "" { sel = tag() }
        END {
            if (ov != "") print ov
            else if (mode != "restore") print sel
            else if (sec == "sel") print "-r"
            else exit 1
        }'
}

# Один цикл: замерить все ноды, выбрать самую быструю, переключиться с учётом
# гистерезиса. Настройки должны быть загружены (speed_balancer_settings).
sb_tick() {
    local rc
    if ! sb_lock_acquire; then
        sb_log "замер уже выполняется — повторный тик пропущен"
        return 1
    fi
    sb_tick_locked "$@"; rc=$?
    sb_lock_release
    return "$rc"
}

sb_tick_locked() {
    if ! xray api bi -s "$sb_api_addr" "$sb_balancer" >/dev/null 2>&1; then
        sb_log "api недоступен ($sb_api_addr) — пропуск"
        return 1
    fi

    # Нода закреплена вручную (xkeen -sb N): автозамер не трогает выбор.
    # Override живёт только в памяти Xray и теряется при его перезапуске,
    # поэтому если он слетел — возвращаем закреплённую ноду на место.
    local pinned tick_rc trim_rc
    tick_rc=0
    pinned=$(sb_pin_get)
    if [ -n "$pinned" ]; then
        if [ "$(sb_current_target)" != "$pinned" ]; then
            if xray api bo -s "$sb_api_addr" -b "$sb_balancer" "$pinned" >/dev/null 2>&1; then
                sb_log "закреплённая нода восстановлена: $pinned"
            else
                sb_log "не удалось восстановить закреплённую ноду: $pinned"
                tick_rc=1
            fi
        else
            sb_log "нода закреплена вручную: $pinned — замер пропущен"
        fi
        sb_log_trim
        trim_rc=$?
        [ "$tick_rc" -ne 0 ] && return "$tick_rc"
        return "$trim_rc"
    fi
    if ! sb_node_list; then
        sb_log "ноды балансировщика '$sb_balancer' не найдены — пропуск"
        return 1
    fi

    local n s best best_speed current current_speed threshold
    tick_rc=0
    best=""; best_speed=0
    current=$(sb_current_target); current_speed=0

    local r code measure_rc
    # построчный перебор: тег может содержать пробелы (см. sb_node_list).
    # </dev/null у замера — чтобы команды внутри не съели stdin-heredoc списка.
    while IFS= read -r n; do
        [ -n "$n" ] || continue
        r=$(sb_measure_node "$n" </dev/null)
        measure_rc=$?
        s=${r%% *}; code=${r#* }
        if [ "$measure_rc" -eq 2 ]; then
            sb_log "не удалось удалить временное routing-правило после замера $n — остальные замеры остановлены"
            sb_log_trim
            return 1
        fi
        if [ "$s" -gt 0 ] 2>/dev/null; then
            sb_log "замер $n: $s КБ/с"
        else
            sb_log "замер $n: 0 КБ/с (код $code)"
        fi
        [ "$n" = "$current" ] && current_speed="$s"
        if [ "$s" -gt "$best_speed" ] 2>/dev/null; then
            best_speed="$s"; best="$n"
        fi
    done <<EOF_NODES
$sb_nodes
EOF_NODES

    if [ -z "$best" ] || [ "$best_speed" -eq 0 ] 2>/dev/null; then
        sb_log "все замеры провалились — выбор не меняем"
        sb_log_trim
        return 1
    fi

    if [ "$best" = "$current" ]; then
        sb_log "быстрейшая нода уже активна: $current ($best_speed КБ/с)"
        sb_log_trim
        return 0
    fi

    # Гистерезис: сменить, только если кандидат быстрее текущей более чем на
    # sb_hysteresis процентов. Если текущую замерить не удалось (0), любой
    # ненулевой кандидат проходит порог. Ведущие нули срезаем, чтобы ash не
    # принял "08"/"09" за восьмеричное число.
    local hyst
    hyst=${sb_hysteresis:-25}
    hyst=${hyst#"${hyst%%[!0]*}"}
    hyst=${hyst:-0}
    threshold=$(( current_speed * (100 + hyst) / 100 ))
    if [ "$best_speed" -gt "$threshold" ]; then
        if xray api bo -s "$sb_api_addr" -b "$sb_balancer" "$best" >/dev/null 2>&1; then
            sb_log "переключение: $current ($current_speed) -> $best ($best_speed КБ/с)"
        else
            sb_log "bo не смог переключить на $best"
            tick_rc=1
        fi
    else
        sb_log "оставляем $current: кандидат $best ($best_speed) не выше порога $threshold КБ/с"
    fi

    sb_log_trim
    trim_rc=$?
    [ "$tick_rc" -ne 0 ] && return "$tick_rc"
    return "$trim_rc"
}
