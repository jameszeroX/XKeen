# Создание директорий и файлов
init_directories() {
    mkdir -p "$xray_log_dir" || { echo "Ошибка: Не удалось создать директорию $xray_log_dir"; exit 1; }
    mkdir -p "$initd_dir" || { echo "Ошибка: Не удалось создать директорию $initd_dir"; exit 1; }
    mkdir -p "$install_dir" || { echo "Ошибка: Не удалось создать директорию $install_dir"; exit 1; }
    mkdir -p "$cron_dir" || { echo "Ошибка: Не удалось создать директорию $cron_dir"; exit 1; }
    touch "$xray_access_log" || { echo "Ошибка: Не удалось создать файл $xray_access_log"; exit 1; }
    touch "$xray_error_log" || { echo "Ошибка: Не удалось создать файл $xray_error_log"; exit 1; }
}

# Root-only runtime state in tmpfs.  Do not use predictable top-level /tmp
# paths: XKeen and its hooks run as root.
_xkeen_secure_rundir() {
    d="/tmp/.xkeen"
    if [ -L "$d" ] || { [ -e "$d" ] && [ ! -d "$d" ]; }; then
        rm -f "$d" 2>/dev/null
    fi
    if [ -d "$d" ]; then
        set -- $(ls -ldn "$d" 2>/dev/null)
        mode="${1%[.+]}"
        owner="$3"
        if [ "$owner" != "0" ] || [ "$mode" != "drwx------" ]; then
            rm -rf "$d" 2>/dev/null
        else
            # Каталог уже существовал и прошёл проверку owner/mode —
            # chmod не нужен, права и так верны.
            printf '%s' "$d"
            return 0
        fi
    fi
    [ -d "$d" ] || mkdir -m 700 "$d" 2>/dev/null || return 1
    chmod 700 "$d" 2>/dev/null || return 1
    printf '%s' "$d"
}

if _xkeen_rundir_base=$(_xkeen_secure_rundir); then
    tmp_ram="$_xkeen_rundir_base/work.$$"
else
    tmp_ram="/proc/xkeen-rundir-unavailable/work.$$"
    echo "Предупреждение: не удалось создать защищённый каталог /tmp/.xkeen, загрузки недоступны" >&2
fi
unset _xkeen_rundir_base

verify_downloads_settings() {
    verify_downloads="warn"
    [ -f "$xkeen_config" ] || return 0
    command -v jq >/dev/null 2>&1 || return 0
    _vd_value=$(printf '%s' "$_xkeen_json_clean" | jq -r '.xkeen.verify_downloads // "warn"' 2>/dev/null)
    case "$_vd_value" in strict|warn|off) verify_downloads="$_vd_value" ;; esac
    unset _vd_value
}

get_yq_dist_url() {
    if [ "$yq_use_workaround" = "true" ] || [ "$softfloat" = "true" ]; then
        printf '%s\n' "$yq_workaround_dist_url"
    else
        printf '%s\n' "$yq_upstream_dist_url"
    fi
}

get_yq_api_url() {
    if [ "$yq_use_workaround" = "true" ] || [ "$softfloat" = "true" ]; then
        printf '%s\n' "$yq_workaround_api_url"
    else
        printf '%s\n' "$yq_api_url"
    fi
}

# Вырезание комментариев перед подачей файла в jq: сам jq принимает только
# строгий JSON, режима JSON5/JSONC у него нет.
#
# Разбор состоянием, а не регуляркой. Регулярка не отличает комментарий от
# строкового значения: `/*` внутри строки склеивался бы со следующим настоящим
# комментарием и вырезал кусок конфига, а ` // ` внутри строки обрезало бы
# значение. Прежняя реализация вдобавок требовала лишнюю `*` внутри блока,
# из-за чего обычный `/* текст */` не вырезался вовсе и jq падал.
#
# inblk намеренно живёт между строками — блочный комментарий многострочный.
# instr сбрасывается на каждой строке: в JSON строка не может содержать
# неэкранированный перевод строки.
strip_json_comments() {
    awk '
    {
        line = ""; i = 1; n = length($0); instr = 0; esc = 0
        while (i <= n) {
            c = substr($0, i, 1)
            if (inblk) {
                if (c == "*" && substr($0, i + 1, 1) == "/") { inblk = 0; i += 2 } else i++
                continue
            }
            if (instr) {
                line = line c
                if (esc) esc = 0
                else if (c == "\\") esc = 1
                else if (c == "\"") instr = 0
                i++
                continue
            }
            if (c == "\"") { instr = 1; line = line c; i++; continue }
            if (c == "/" && substr($0, i + 1, 1) == "*") { inblk = 1; i += 2; continue }
            if (c == "/" && substr($0, i + 1, 1) == "/") break
            line = line c; i++
        }
        print line
    }' "$@"
}
# Разобранный без комментариев xkeen.json — считается один раз на инвокейшн
# и переиспользуется verify_downloads_settings/retries_download_settings/
# get_rci_token, чтобы не форкать awk трижды на один и тот же файл.
[ -f "$xkeen_config" ] && _xkeen_json_clean=$(strip_json_comments "$xkeen_config" 2>/dev/null)
verify_downloads_settings

# Заменить/вставить ЗНАЧЕНИЕ (объект, массив ИЛИ скаляр — строка, число,
# true/false/null) по пути ключей ($1, через точку, напр. "xkeen.killswitch"
# или "xkeen.xray.speed_balancer") новым значением ($2) в файле ($3),
# сохранив ВЕСЬ остальной текст файла побайтово — включая комментарии.
#
# Все ключи пути, КРОМЕ последнего, обязаны либо уже быть объектами (тогда
# в них "заходят" дальше), либо отсутствовать (тогда для них строится
# недостающая обёртка). Последний ключ пути — это то, что реально
# заменяется/вставляется, и он может быть значением ЛЮБОГО типа.
#
# Код возврата:
#   0 — значение по пути найдено и заменено;
#   1 — путь (или его часть, включая последний ключ) отсутствовал —
#       недостающее построено и вставлено в глубочайший существующий
#       объект (при необходимости — в корень файла);
#   2 — конфликт: какой-то ИЗ ПРОМЕЖУТОЧНЫХ ключей пути существует, но это
#       не объект, либо у существующего значения повреждены скобки/кавычки —
#       файл на stdout возвращён без изменений;
#   4 — файл на входе даже не открывается как JSON-объект.
jc_set_path() {
    JC_PATH="$1" JC_NEW="$2" awk '
    function mask_comments(s,   out, i, c, nextc, instr, esc, inblk, inlinec) {
      out = ""; instr = 0; esc = 0; inblk = 0; inlinec = 0
      for (i = 1; i <= length(s); i++) {
        c = substr(s,i,1); nextc = substr(s,i+1,1)
        if (inlinec) {
          if (c == "\n") { inlinec = 0; out = out c } else out = out " "
        } else if (inblk) {
          if (c == "*" && nextc == "/") { inblk = 0; out = out "  "; i++ }
          else out = out (c == "\n" ? c : " ")
        } else if (instr) {
          out = out c
          if (esc) esc = 0
          else if (c == "\\") esc = 1
          else if (c == "\"") instr = 0
        } else if (c == "\"") { instr = 1; out = out c }
        else if (c == "/" && nextc == "/") { inlinec = 1; out = out "  "; i++ }
        else if (c == "/" && nextc == "*") { inblk = 1; out = out "  "; i++ }
        else out = out c
      }
      return out
    }

    function reindent(s, pad,   n, i, parts, out) {
      n = split(s, parts, "\n")
      if (n < 2) return s
      out = parts[1]
      for (i = 2; i <= n; i++) out = out "\n" pad parts[i]
      return out
    }

    # Найти строковый ключ key (включая кавычки) на верхнем уровне объекта
    # [from, to] (depth == 0), за которым следует ":". Игнорирует комментарии,
    # строковые значения и ключи во вложенных объектах/массивах.
    function find_key_in_obj(buf, key, from, to,   i, n, depth, c, c2, ss, esc, klen, j) {
      i = from + 1; n = to - 1; depth = 0; klen = length(key)
      while (i <= n) {
        c = substr(buf, i, 1)
        if (c == "/" && i < n) {
          c2 = substr(buf, i + 1, 1)
          if (c2 == "/") {
            i += 2
            while (i <= n && substr(buf, i, 1) != "\n") i++
            i++; continue
          }
          if (c2 == "*") {
            i += 2
            while (i < n && !(substr(buf, i, 1) == "*" && substr(buf, i + 1, 1) == "/")) i++
            i += 2; continue
          }
        }
        if (c == "\"") {
          ss = i; i++; esc = 0
          while (i <= n) {
            c2 = substr(buf, i, 1)
            if (esc) { esc = 0 }
            else if (c2 == "\\") { esc = 1 }
            else if (c2 == "\"") { break }
            i++
          }
          if (depth == 0 && (i - ss + 1) == klen && substr(buf, ss, klen) == key) {
            j = i + 1
            while (j <= n && substr(buf, j, 1) ~ /[ \t\r\n]/) j++
            if (j <= n && substr(buf, j, 1) == ":") return ss
          }
          i++; continue
        }
        if (c == "{" || c == "[") depth++
        else if (c == "}" || c == "]") depth--
        i++
      }
      return 0
    }

    # Найти ключ key внутри [from,to] и убедиться, что его значение — ОБЪЕКТ.
    # Нужна для промежуточных уровней пути, в которые предстоит "войти".
    # out[1]/out[2] — скобки объекта, out[3] — позиция ключа.
    # 1 — нашли объект; 0 — ключа нет; 2 — ключ есть, но не объект/битые скобки.
    function locate_obj(buf, key, from, to, out,   kp, i, n, depth, instr, esc, c, ai) {
      kp = find_key_in_obj(buf, key, from, to)
      if (kp == 0) return 0
      i = kp + length(key); n = to
      while (i <= n && substr(buf,i,1) != ":") i++
      if (i > n) return 2
      i++
      while (i <= n && substr(buf,i,1) ~ /[ \t\r\n]/) i++
      if (i > n || substr(buf,i,1) != "{") return 2
      depth=0; instr=0; esc=0; ai = i
      for (; i <= n; i++) {
        c = substr(buf,i,1)
        if (instr) { if (esc) esc=0; else if (c=="\\") esc=1; else if (c=="\"") instr=0 }
        else { if (c=="\"") instr=1; else if (c=="{") depth++;
               else if (c=="}") { depth--; if (depth==0) { out[1]=ai; out[2]=i; out[3]=kp; return 1 } } }
      }
      return 2
    }

    # Найти ключ key внутри [from,to] и вернуть границы его ЗНАЧЕНИЯ ЛЮБОГО
    # ТИПА: объект/массив (по балансу скобок), строка (до непроэкранированной
    # закрывающей кавычки) или "голый" литерал — число/true/false/null (до
    # первого символа, которым такой литерал кончиться не может).
    # out[1]/out[2] — первая/последняя позиция значения, out[3] — позиция ключа.
    # 1 — нашли; 0 — ключа нет; 2 — ключ есть, но не удалось разобрать значение.
    function locate_value(buf, key, from, to, out,   kp, i, n, c, esc, instr, depth, openc, closec) {
      kp = find_key_in_obj(buf, key, from, to)
      if (kp == 0) return 0
      i = kp + length(key); n = to
      while (i <= n && substr(buf,i,1) != ":") i++
      if (i > n) return 2
      i++
      while (i <= n && substr(buf,i,1) ~ /[ \t\r\n]/) i++
      if (i > n) return 2
      c = substr(buf,i,1)
      if (c == "\"") {
        vs = i; i++; esc = 0
        for (; i <= n; i++) {
          cc = substr(buf,i,1)
          if (esc) { esc = 0; continue }
          if (cc == "\\") { esc = 1; continue }
          if (cc == "\"") { out[1]=vs; out[2]=i; out[3]=kp; return 1 }
        }
        return 2
      }
      if (c == "{" || c == "[") {
        openc = c; closec = (c == "{") ? "}" : "]"
        depth = 0; instr = 0; esc = 0; vs = i
        for (; i <= n; i++) {
          cc = substr(buf,i,1)
          if (instr) { if (esc) esc=0; else if (cc=="\\") esc=1; else if (cc=="\"") instr=0 }
          else {
            if (cc == "\"") instr = 1
            else if (cc == openc) depth++
            else if (cc == closec) { depth--; if (depth == 0) { out[1]=vs; out[2]=i; out[3]=kp; return 1 } }
          }
        }
        return 2
      }
      # Голый литерал: число / true / false / null — до первого символа,
      # которым он кончиться не может (пробел, запятая, скобка, комментарий).
      vs = i
      while (i <= n) {
        cc = substr(buf,i,1)
        if (cc ~ /[ \t\r\n,}\]]/) break
        if (cc == "/" && (substr(buf,i+1,1) == "/" || substr(buf,i+1,1) == "*")) break
        i++
      }
      if (i == vs) return 2
      out[1] = vs; out[2] = i - 1; out[3] = kp
      return 1
    }

    function locate_root(buf, out,   i, n, depth, instr, esc, c, ai) {
      n = length(buf); i = 1
      while (i <= n && substr(buf,i,1) != "{") i++
      if (i > n) return 0
      depth=0; instr=0; esc=0; ai = i
      for (; i <= n; i++) {
        c = substr(buf,i,1)
        if (instr) { if (esc) esc=0; else if (c=="\\") esc=1; else if (c=="\"") instr=0 }
        else { if (c=="\"") instr=1; else if (c=="{") depth++;
               else if (c=="}") { depth--; if (depth==0) { out[1]=ai; out[2]=i; out[3]=0; return 1 } } }
      }
      return 0
    }

    # Обёртка для недостающих ключей keys[lo..hi] со значением val на самом
    # глубоком уровне (val может быть чем угодно — объектом или скаляром).
    function build_wrap(keys, lo, hi, val, pad,   inner) {
      if (lo == hi) return "\"" keys[lo] "\": " reindent(val, pad)
      inner = pad "  "
      return "\"" keys[lo] "\": {\n" inner build_wrap(keys, lo + 1, hi, val, inner) "\n" pad "}"
    }

    { buf = buf $0 "\n" }
    END {
      original = buf
      buf = mask_comments(buf)
      new = ENVIRON["JC_NEW"]
      npath = split(ENVIRON["JC_PATH"], keys, ".")

      if (!locate_root(buf, cur)) { printf "%s", original; exit 4 }

      # Промежуточные уровни (все, кроме последнего ключа пути) обязаны
      # быть объектами, чтобы в них можно было "войти".
      matched = 0
      for (lvl = 1; lvl < npath; lvl++) {
        key = "\"" keys[lvl] "\""
        r = locate_obj(buf, key, cur[1], cur[2], nxt)
        if (r == 1) { cur[1]=nxt[1]; cur[2]=nxt[2]; cur[3]=nxt[3]; matched = lvl; continue }
        if (r == 2) { printf "%s", original; exit 2 }
        break   # r == 0: этого промежуточного ключа нет — дальше только вставка
      }

      if (matched == npath - 1) {
        # Все родители найдены — последний ключ пути ищем как значение
        # ЛЮБОГО типа (не обязательно объект).
        key = "\"" keys[npath] "\""
        r = locate_value(buf, key, cur[1], cur[2], leaf)
        if (r == 1) {
          vs = leaf[1]; ve = leaf[2]; kp = leaf[3]
          ls = kp
          while (ls > 1 && substr(buf, ls - 1, 1) != "\n") ls--
          pad = substr(buf, ls, kp - ls)
          if (pad ~ /[^ \t]/) { gsub(/\n[ \t]*/, " ", new); pad = "" }
          printf "%s%s%s", substr(original,1,vs-1), reindent(new, pad), substr(original,ve+1)
          exit 0
        }
        if (r == 2) { printf "%s", original; exit 2 }
        # r == 0: последнего ключа нет — вставляем ниже как единственный
        # недостающий уровень (matched уже == npath-1).
      }

      # Не хватает keys[matched+1 .. npath] (может быть как только последний
      # ключ, так и несколько уровней сразу) — строим хвост и вставляем сразу
      # после открывающей "{" самого глубокого найденного объекта.
      i = cur[1]; n = cur[2]
      j = i + 1
      while (j <= n && substr(buf,j,1) ~ /[ \t\r\n]/) j++

      if (cur[3] > 0) {
        ls = cur[3]
        while (ls > 1 && substr(buf, ls - 1, 1) != "\n") ls--
        base = substr(buf, ls, cur[3] - ls)
        if (base ~ /[^ \t]/) base = ""
      } else base = ""
      pad = base "  "
      if (substr(buf,j,1) != "}") {
        ks = j
        while (ks > 1 && substr(buf, ks - 1, 1) != "\n") ks--
        cand = substr(buf, ks, j - ks)
        if (cand != "" && cand !~ /[^ \t]/) pad = cand
      }

      block = build_wrap(keys, matched + 1, npath, new, pad)
      before = substr(original,1,i); after = substr(original,i+1)
      if (substr(buf,j,1) == "}") {
        if (substr(original, i + 1, j - i - 1) !~ /[^ \t\r\n]/) after = substr(original, j)
        printf "%s\n%s%s\n%s%s", before, pad, block, base, after
      }
      else
        printf "%s\n%s%s,%s", before, pad, block, after
      exit 1
    }' "$3"
}

# Функция синтаксической валидации xkeen.json
# Возвращает 0, если файл — валидный JSON (после вырезания комментариев).
# При ошибке печатает текст ошибки jq (с номером строки/столбца — они
# соответствуют номерам строк в исходном файле, т.к. strip_json_comments
# построчно сохраняет их количество) и возвращает 1.
validate_xkeen_json_syntax() {
    local err
    # Без jq проверить нечего. Раньше сообщение шелла "jq: not found"
    # попадало в err и выдавалось за синтаксическую ошибку файла.
    command -v jq >/dev/null 2>&1 || return 0
    err=$(strip_json_comments "$xkeen_config" | jq . 2>&1 >/dev/null)
    if [ -n "$err" ]; then
        echo -e "  ${red}Ошибка${reset}: файл ${yellow}xkeen.json${reset} содержит синтаксические ошибки JSON:\n"
        echo "$err" | sed 's/^/    /'
        return 1
    fi
    return 0
}

# Предварительная проверка xkeen.json — самое первое действие любой команды,
# до пробы RCI, автосоздания токена, проверки пакетов и т.п.
#
# Битый xkeen.json иначе обнаруживался только в init-скрипте при запуске
# прокси (validate_xkeen_json в 04_register_init.sh), а к тому моменту
# auto_setup_rci_token уже успевал создать токен в роутере и не мог записать
# его в файл: при каждом повторном запуске создавался ещё один токен.
#
# Критерий тот же, что у validate_xkeen_json: JSON после вырезания
# комментариев должен разбираться и давать значение (пустой файл — ошибка).
#
# Команды, которым битый файл не мешает (справка, остановка, статус,
# диагностика, восстановление из резервной копии, удаление), не блокируются:
# иначе файл нельзя было бы починить штатными средствами. Команда считается
# такой, только если ВСЕ её ключи входят в список (как у -stop/-status ниже);
# значения без "-" (auto, on, off, vX.Y.Z) ключами не считаются.
# Для них защита от создания токена остаётся в auto_setup_rci_token.
# Позиционные параметры xkeen здесь видны: файл подключается из import.sh.
xkeen_json_preflight() {
    local _xjp_exempt=1 _xjp_arg

    _xkeen_json_invalid=""
    [ -f "$xkeen_config" ] || return 0
    command -v jq >/dev/null 2>&1 || return 0

    # Файл валиден — ничего не делаем (проверка тихая, как в init-скрипте)
    if printf '%s' "$_xkeen_json_clean" | jq -e . >/dev/null 2>&1; then
        return 0
    fi

    for _xjp_arg in "$@"; do
        case "$_xjp_arg" in
            -h|-help|-v|-version|-about|-ad|-donate|-af|-feedback) ;;
            -stop|-status|-diag|-kbr|-remove|-dk|-toff) ;;
            -*) _xjp_exempt=0; break ;;
        esac
    done
    # Команда, которой битый файл не мешает: не блокируем и молчим, но
    # запоминаем, что файл невалиден — проба RCI ниже не должна пытаться
    # создать токен (он не запишется в файл).
    if [ "$_xjp_exempt" = 1 ]; then
        _xkeen_json_invalid=1
        return 0
    fi

    if ! validate_xkeen_json_syntax >&2; then
        :
    elif ! printf '%s' "$_xkeen_json_clean" | jq -e . >/dev/null 2>&1; then
        printf "  ${red}Ошибка${reset}: файл ${yellow}xkeen.json${reset} пуст или не содержит данных JSON\n" >&2
    else
        return 0
    fi

    printf "\n  Исправьте файл ${yellow}%s${reset} и повторите команду\n\n" "$xkeen_config" >&2
    exit 1
}
xkeen_json_preflight "$@"

# Параметры повтора загрузок
retries_download_settings() {
    retries_download=1
    retry_delay_download=2

    if [ -f "$xkeen_config" ] && command -v jq >/dev/null 2>&1; then
        local parsed_val
        parsed_val=$(printf '%s' "$_xkeen_json_clean" | jq -r '.xkeen.retries_download // empty' 2>/dev/null)

        if [ -n "$parsed_val" ] && [ "$parsed_val" -gt 0 ] 2>/dev/null; then
            retries_download="$parsed_val"
        fi

        local parsed_delay
        parsed_delay=$(printf '%s' "$_xkeen_json_clean" | jq -r '.xkeen.retry_delay_download // empty' 2>/dev/null)
        if [ -n "$parsed_delay" ] && [ "$parsed_delay" -gt 0 ] 2>/dev/null; then
            retry_delay_download="$parsed_delay"
        fi
    fi
}
retries_download_settings

# Пользовательская директория резервных копий (.xkeen.backups_dir в xkeen.json).
# Значение по умолчанию — $backups_dir из 01_info_variable.sh (/opt/backups).
# Допустимые формы:
#   "backups_dir": "my_backups"          -> /opt/my_backups
#   "backups_dir": "/mnt/usb/backups"    -> абсолютный путь как есть
# Разрешены только символы A-Z a-z 0-9 . _ - /, сегменты "." и ".." запрещены.
# Системные каталоги (/opt/etc, /opt/sbin, /opt/tmp и т.п.), каталоги самого
# XKeen и пути короче двух уровней отклоняются: delete_all удаляет эту
# директорию через rm -rf. При любой ошибке используется значение по умолчанию.
backups_dir_settings() {
    local _bd_value _bd_path _bd_protected _bd_bad=""
    backups_dir_invalid=""

    [ -f "$xkeen_config" ] || return 0
    command -v jq >/dev/null 2>&1 || return 0

    _bd_value=$(printf '%s' "$_xkeen_json_clean" | jq -r '
        if (.xkeen.backups_dir | type) == "string" then .xkeen.backups_dir else empty end
    ' 2>/dev/null)
    [ -n "$_bd_value" ] || return 0

    case "$_bd_value" in
        *[!A-Za-z0-9._/-]*) _bd_bad="содержит недопустимые символы" ;;
    esac

    if [ -z "$_bd_bad" ]; then
        case "$_bd_value" in
            /*) _bd_path="$_bd_value" ;;
            *)  _bd_path="/opt/$_bd_value" ;;
        esac
        # Убираем повторные и завершающие слэши
        _bd_path=$(printf '%s' "$_bd_path" | sed 's#//*#/#g; s#/$##')

        case "/$_bd_path/" in
            */../*|*/./*) _bd_bad="содержит сегменты '.' или '..'" ;;
        esac
    fi

    if [ -z "$_bd_bad" ]; then
        case "${_bd_path#/}" in
            */*) ;;
            *) _bd_bad="слишком короткий путь" ;;
        esac
    fi

    if [ -z "$_bd_bad" ]; then
        for _bd_protected in /opt/bin /opt/sbin /opt/etc /opt/lib /opt/var /opt/tmp \
            /opt/share /opt/root /opt/home /opt/usr /opt/libexec /opt/include /opt/mnt \
            "$install_dir" "$xkeen_dir" "$xkeen_cfg" "$tmp_dir" "$log_dir" "$initd_dir" \
            "$geo_dir" "$cron_dir" "$mihomo_conf_dir" "$xray_conf_dir" "$register_dir"; do
            if [ "$_bd_path" = "$_bd_protected" ]; then
                _bd_bad="совпадает с системным каталогом"
                break
            fi
        done
        case "$_bd_path/" in
            "$xkeen_dir"/*) _bd_bad="находится внутри каталога скриптов XKeen" ;;
        esac
    fi

    if [ -n "$_bd_bad" ]; then
        backups_dir_invalid="$_bd_bad"
        return 0
    fi

    backups_dir="$_bd_path"
}

backups_dir_warn() {
    [ -n "$backups_dir_invalid" ] || return 0
    XKEEN_BACKUPS_DIR_PENDING=1
    export XKEEN_BACKUPS_DIR_PENDING
    return 0
}

backups_dir_warn_flush() {
    [ -n "$XKEEN_BACKUPS_DIR_PENDING" ] || return 0
    unset XKEEN_BACKUPS_DIR_PENDING
    [ -n "$backups_dir_invalid" ] || return 0
    printf "\n  ${yellow}Предупреждение${reset}: параметр ${light_blue}backups_dir${reset} в ${yellow}xkeen.json${reset} отклонён (%s), резервные копии сохранены в ${yellow}%s${reset}\n" "$backups_dir_invalid" "$backups_dir" >&2
    return 0
}
backups_dir_settings

# Лимит хранения резервных копий (.xkeen.backups.max_count в xkeen.json).
# Возвращает целое число >= 1 или пустую строку (без ограничения).
backups_max_count() {
    [ -f "$xkeen_config" ] || return 0
    strip_json_comments "$xkeen_config" | jq -r '
        if type == "object" and (.xkeen | type == "object") and (.xkeen.backups | type == "object") then
            .xkeen.backups.max_count | if (type == "number" and . >= 1 and floor == .) then tostring else empty end
        else empty end
    ' 2>/dev/null
}

# Удаляет старые резервные копии в $backups_dir с указанным суффиксом,
# оставляя не более max_count самых свежих (по mtime).
backups_rotate() {
    local suffix="$1" raw="" max="" count=0 entry="" list="" d="" ts=""
    [ -n "$suffix" ] && [ -n "${backups_dir:-}" ] && [ -d "$backups_dir" ] || return 0
    max=$(backups_max_count)
    case "$max" in ''|0|*[!0-9]*) return 0 ;; esac
    case "$suffix" in _configs_mihomo|_configs_xray|"_xkeen_v*") ;; *) return 0 ;; esac
    # Сортируем только имена штатного формата. Ошибка stat отменяет ротацию.
    list=$(
        for d in "$backups_dir"/*$suffix; do
            [ -d "$d" ] && [ ! -L "$d" ] || continue
            entry=${d##*/}
            case "$entry" in *[!A-Za-z0-9._-]*) continue ;; esac
            printf '%s\n' "$entry" | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}_[0-9]{2}-[0-9]{2}(-[0-9]{2})?_(configs_(mihomo|xray)|xkeen_v[0-9][0-9.]*([_-][a-zA-Z0-9.-]+)?)$' || continue
            ts=$(stat -c %Y "$d" 2>/dev/null) || {
                raw=$(stat -t "$d" 2>/dev/null) || exit 1
                ts=$(printf '%s\n' "$raw" | awk 'NF>=15 {print $(NF-2)}')
            }
            case "$ts" in ''|*[!0-9]*) exit 1 ;; esac
            printf '%s %s\n' "$ts" "$entry"
        done
    ) || return 0
    [ -n "$list" ] || return 0
    list=$(printf '%s\n' "$list" | sort -rn) || return 0
    while read -r ts entry; do
        count=$((count + 1))
        [ "$count" -gt "$max" ] || continue
        d="$backups_dir/$entry"
        [ -d "$d" ] && [ ! -L "$d" ] || continue
        rm -rf "${d:?}" 2>/dev/null || return 1
    done <<EOF
$list
EOF
    return 0
}

# Функция извлечения rci-токена
get_rci_token() {
    rci_token=""
    [ ! -f "$xkeen_config" ] && return 1
    command -v jq >/dev/null 2>&1 || return 1

    _grt_value=$(printf '%s' "$_xkeen_json_clean" | jq -er '
        if type != "object" then error("root is not an object")
        elif (.xkeen | type) != "object" then ""
        elif (.xkeen | has("rci_token") | not) then ""
        elif (.xkeen.rci_token | type) != "string" then ""
        elif (.xkeen.rci_token | explode | all(.[];
            . == 43 or (. >= 45 and . <= 57) or (. >= 65 and . <= 90) or
            (. >= 97 and . <= 122) or . == 61 or . == 95 or . == 126
        )) then .xkeen.rci_token
        else error("invalid token characters") end
    ' 2>/dev/null) || return 1
    rci_token="$_grt_value"
    unset _grt_value
    return 0
}
get_rci_token

# Автоматическое создание RCI-токена (KeeneticOS 5.2 и новее)
#
# Берём значение токена из вывода генерации
extract_rci_token() {
    printf '%s\n' "$1" | awk '
        found { gsub(/^[ \t\r]+|[ \t\r]+$/, ""); if ($0 != "") { print; exit } next }
        /^[ \t]*value:/ {
            sub(/^[ \t]*value:[ \t]*/, ""); gsub(/[ \t\r]+$/, "")
            if ($0 != "") { print; exit }
            found = 1
        }'
}

# Записываем токен в xkeen.json (ключ xkeen.rci_token), остальной файл не трогаем
write_rci_token() {
    local _wrt_tmp _wrt_rc
    _wrt_tmp="${xkeen_config}.tmp.$$"

    if [ ! -f "$xkeen_config" ]; then
        mkdir -p "$xkeen_cfg" 2>/dev/null || return 1
        chmod 700 "$xkeen_cfg" 2>/dev/null
        printf '{\n}\n' > "$xkeen_config" || return 1
        chmod 600 "$xkeen_config" 2>/dev/null
    fi

    jc_set_path "xkeen.rci_token" "\"$1\"" "$xkeen_config" > "$_wrt_tmp"; _wrt_rc=$?

    # rc=0 - значение заменено, rc=1 - ключ добавлен; остальное - ошибка разбора файла
    if { [ "$_wrt_rc" = 0 ] || [ "$_wrt_rc" = 1 ]; } \
        && [ -s "$_wrt_tmp" ] \
        && { ! command -v jq >/dev/null 2>&1 || strip_json_comments "$_wrt_tmp" | jq -e . >/dev/null 2>&1; } \
        && chmod 600 "$_wrt_tmp" && mv -f "$_wrt_tmp" "$xkeen_config"; then
        return 0
    fi

    rm -f "$_wrt_tmp"
    return 1
}

# Генерация токена через ndmc и запись в xkeen.json.
# Аргумент (необязательный): версия прошивки для сообщения.
# Возврат 0 — токен создан и записан (rci_token в окружении обновлён),
# 1 — не получилось (причина уже выведена).
auto_setup_rci_token() {
    local _ast_out _ast_token

    # Токен нельзя ни записать в битый xkeen.json, ни потом найти: он остался
    # бы в роутере лишним. Проверяем ДО генерации и ничего не создаём.
    if [ -f "$xkeen_config" ] && ! validate_xkeen_json_syntax >&2; then
        printf "\n  Токен не создан: сначала исправьте ${yellow}%s${reset}\n" "$xkeen_config" >&2
        return 1
    fi

    if [ -n "$rci_token" ]; then
        printf "  RCI роутера отклонил ${light_blue}rci_token${reset} из ${yellow}xkeen.json${reset}, создаём новый\n"
    elif [ -n "$1" ]; then
        printf "  Обнаружена прошивка KeeneticOS ${light_blue}%s${reset}, требуется ${yellow}RCI-токен${reset}\n" "$(normalize_keenetic_release "$1")"
    else
        printf "  RCI роутера требует ${yellow}токен доступа${reset} (KeeneticOS 5.2 и новее), создаём его\n"
    fi

    if ! command -v ndmc >/dev/null 2>&1; then
        printf "  ${red}Ошибка${reset}: утилита ${yellow}ndmc${reset} не найдена, токен не создан\n" >&2
        return 1
    fi

    _ast_out=$(ndmc -c 'authentication token generate XKeen' 2>&1)
    _ast_token=$(extract_rci_token "$_ast_out")

    case "$_ast_token" in
        ""|*[!A-Za-z0-9._~+/=-]*)
            printf "  ${red}Ошибка${reset}: не удалось сгенерировать токен автоматически\n" >&2
            case "$_ast_out" in
                *"invalid username"*)
                    printf "  Пользователю ${yellow}admin${reset} должны быть выданы права на ${yellow}«Веб-конфигуратор»${reset}\n" >&2
                    printf "  (даже если создан другой пользователь с правами администратора)\n" >&2
                    ;;
                *)
                    printf "  Команда ${yellow}ndmc -c${reset} работает только в нативной SSH-консоли роутера,\n" >&2
                    printf "  при входе через telnet и ${yellow}exec sh${reset} она недоступна\n" >&2
                    ;;
            esac
            return 1
            ;;
    esac

    if ! write_rci_token "$_ast_token"; then
        printf "  ${red}Ошибка${reset}: токен создан, но не удалось записать его в ${yellow}%s${reset}\n" "$xkeen_config" >&2
        printf "  Добавьте вручную в объект \"xkeen\": ${light_blue}\"rci_token\": \"%s\"${reset}\n" "$_ast_token" >&2
        return 1
    fi

    # Обновляем кэш разобранного файла и переменную rci_token
    [ -f "$xkeen_config" ] && _xkeen_json_clean=$(strip_json_comments "$xkeen_config" 2>/dev/null)
    get_rci_token
    printf "  ${green}RCI-токен создан${reset} и записан в ${yellow}%s${reset}\n\n" "$xkeen_config"
    return 0
}

# Проверка доступности RCI. --noproxy '*': запрос идёт на loopback и не должен
# уходить через http_proxy/all_proxy из окружения (иначе 401/403 может
# вернуть прокси, а не RCI). Заголовок токена шлём только если токен задан.
rci_probe_code() {
    if [ -n "$rci_token" ]; then
        curl --noproxy '*' --connect-timeout 2 -m 5 -ksS -o /dev/null -w "%{http_code}" -H "X-Ndma-Tkn: $rci_token" "127.0.0.1:79/rci/show/version" 2>/dev/null
    else
        curl --noproxy '*' --connect-timeout 2 -m 5 -ksS -o /dev/null -w "%{http_code}" "127.0.0.1:79/rci/show/version" 2>/dev/null
    fi
}

# Проба с перепроверкой 401/403 (до 3 попыток), остальные коды возвращаются сразу
rci_probe_code_retry() {
    local _rpr_i=0 _rpr_code=""
    while [ "$_rpr_i" -lt 3 ]; do
        _rpr_code=$(rci_probe_code)
        case "$_rpr_code" in
            401|403) _rpr_i=$((_rpr_i + 1)); [ "$_rpr_i" -lt 3 ] && sleep 1 ;;
            *) break ;;
        esac
    done
    printf '%s' "$_rpr_code"
}

# Версия прошивки
get_keenetic_release() {
    if [ -n "$rci_token" ]; then
        curl -s --noproxy '*' --connect-timeout 3 -m 5 -H "X-Ndma-Tkn: $rci_token" 127.0.0.1:79/rci/show/version 2>/dev/null
    else
        curl -s --noproxy '*' --connect-timeout 3 -m 5 127.0.0.1:79/rci/show/version 2>/dev/null
    fi | sed -n 's/.*"release"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1
}

is_firmware_52_or_newer() {
    printf '%s\n' "$1" | awk -F. '{ exit !(($1 + 0 > 5) || ($1 + 0 == 5 && $2 + 0 >= 2)) }'
}

# Версия прошивки через ndmc, в обход RCI (на таких прошивках RCI без токена отвечает 401/403).
# Работает только в нативной SSH-консоли роутера; при недоступности ndmc вывод пуст.
get_keenetic_release_ndmc() {
    command -v ndmc >/dev/null 2>&1 || return 1
    ndmc -c 'show version' 2>/dev/null | tr -d '\r' | \
        sed -n 's/^[[:space:]]*release:[[:space:]]*//p' | head -n 1
}

# Приводим строку release ("5.1.9" или "5.01.A.9.0-0") к виду MAJOR.MINOR.PATCH
normalize_keenetic_release() {
    printf '%s\n' "$1" | awk -F'[.-]' '{
        patch = ($3 ~ /^[0-9]+$/) ? $3 : $4
        printf "%d.%d.%d\n", $1, $2, patch
    }'
}

# Если прошивка входит в список несовместимых — выводим её версию
# и возвращаем 0, иначе возвращаем 1. Если версию определить
# не удалось, прошивка не считается несовместимой.
detect_blocked_keenetic_release() {
    local _dbk_release _dbk_norm _dbk_v
    _dbk_release=$(get_keenetic_release)
    [ -z "$_dbk_release" ] && _dbk_release=$(get_keenetic_release_ndmc)
    [ -z "$_dbk_release" ] && return 1
    _dbk_norm=$(normalize_keenetic_release "$_dbk_release")
    for _dbk_v in $broken_os; do
        if [ "$_dbk_norm" = "$_dbk_v" ]; then
            printf '%s' "$_dbk_norm"
            return 0
        fi
    done
    return 1
}

# Справка, диагностика, восстановление и удаление разрешены preflight-проверкой
# xkeen.json и не требуют успешной RCI-пробы для входа в CLI. В частности,
# недействительный токен не должен блокировать аварийные команды. Этот файл
# подключается из import.sh ДО разбора команд в xkeen, поэтому проверяем все
# аргументы: смешанный вызов, например -stop -start, по-прежнему требует RCI.
# Любая другая команда (в т.ч. в связке: xkeen -stop -start) и запуск без
# аргументов проверяют токен, как и раньше.
_rci_probe_needed=1
if [ $# -gt 0 ]; then
    _rci_probe_needed=0
    for _rci_arg in "$@"; do
        case "$_rci_arg" in
            -h|-help|-v|-version|-about|-ad|-donate|-af|-feedback) ;;
            -stop|-status|-diag|-kbr|-remove|-dk|-toff) ;;
            *) _rci_probe_needed=1; break ;;
        esac
    done
    unset _rci_arg
fi

# 401/403 перепроверяем (до 3 попыток)
# Остальные коды (в т.ч. 000) не считаем
# проблемой токена — поведение прежнее.
http_code=""
_rci_probe_i=0
while [ "$_rci_probe_needed" = "1" ] && [ "$_rci_probe_i" -lt 3 ]; do
    http_code=$(rci_probe_code)
    case "$http_code" in
        401|403) _rci_probe_i=$((_rci_probe_i + 1)); [ "$_rci_probe_i" -lt 3 ] && sleep 1 ;;
        *) break ;;
    esac
done
unset _rci_probe_i

# RCI отказал в доступе: проверяем, не прошивка ли из списка с неработающей
# генерацией токена. Тогда автосоздание токена бессмысленно, а совет «создайте
# токен в веб-интерфейсе» неверен. Рабочий токен (код 200) этим не затрагивается.
_rci_blocked=""
case "$http_code" in
    401|403) _rci_blocked=$(detect_blocked_keenetic_release) ;;
esac

# Проверка: токен нужен, но отсутствует или отвергнут
if [ "$_rci_probe_needed" = "1" ] && [ -t 0 ] && [ -t 1 ]; then
    _rci_need_token=0
    _rci_release=""
    case "$http_code" in
        401|403)
            _rci_need_token=1
            ;;
        200)
            if [ -z "$rci_token" ]; then
                _rci_release=$(get_keenetic_release)
                if [ -n "$_rci_release" ] && is_firmware_52_or_newer "$_rci_release"; then
                    _rci_need_token=1
                fi
            fi
            ;;
    esac
    if [ "$_rci_need_token" = "1" ] && [ -z "$_rci_blocked" ] && [ -z "$_xkeen_json_invalid" ] && auto_setup_rci_token "$_rci_release"; then
        http_code=$(rci_probe_code_retry)
    fi
    unset _rci_need_token _rci_release
fi
unset _rci_probe_needed

case "$http_code" in
    401|403)
        if [ -n "$_rci_blocked" ]; then
            printf "  ${red}Ошибка${reset}: RCI роутера отказал в доступе (HTTP ${http_code}), а на прошивке ${yellow}KeeneticOS %s${reset}\n  получить ${light_blue}токен доступа${reset} невозможно: в этой версии нет механизма его создания\n  ни в веб-интерфейсе, ни через ${yellow}ndmc${reset}. Разработчики Keenetic признали проблему.\n\n  Обновите KeeneticOS до версии, в которой проблема исправлена\n" "$_rci_blocked" >&2
        elif [ -n "$_xkeen_json_invalid" ]; then
            printf "  ${red}Ошибка${reset}: RCI роутера отказал в доступе (HTTP ${http_code}), а ${yellow}xkeen.json${reset} содержит синтаксические ошибки,\n  поэтому токен доступа прочитать и создать нельзя. Исправьте файл ${yellow}%s${reset}\n" "$xkeen_config" >&2
        elif [ -n "$rci_token" ]; then
            printf "  ${red}Ошибка${reset}: RCI роутера отклонил ${light_blue}токен доступа${reset} из ${yellow}xkeen.json${reset} (HTTP ${http_code})

  Токен недействителен или устарел. Создайте новый в веб-интерфейсе
  или удалите ${light_blue}rci_token${reset} из ${yellow}xkeen.json${reset}, если ваша прошивка его не требует\n" >&2
        else
            printf "  ${red}Ошибка${reset}: RCI роутера отказал в доступе (HTTP ${http_code}), ${light_blue}токен доступа${reset} не задан

  Для ${green}KeeneticOS 5.2${reset} и выше требуется ${light_blue}токен доступа${reset}
  Создайте его в веб-интерфейсе и укажите в ${yellow}xkeen.json${reset}\n" >&2
        fi
        exit 1
        ;;
esac
unset _rci_blocked

# Параметры curl
curl_api() {
    if [ -n "$rci_token" ]; then
        curl --noproxy '*' --connect-timeout 2 -m 5 -kfsS -H "X-Ndma-Tkn: $rci_token" "$@"
    else
        curl --noproxy '*' --connect-timeout 2 -m 5 -kfsS "$@"
    fi
}

curl_with_timeout() {
    # Функция динамической очистки и форматирования баров в реальном времени
    indent_stderr_live() {
        # Меняем RS (разделитель строк) в awk на '\r'
        awk -v RS='\r' '{
            # Удаляем мусор (таблицы, ошибки curl)
            if ($0 ~ /(% Total|Average Speed|Time Current|curl:)/) next;
            if ($0 ~ /^[[:space:]]*$/) next;

            # Если это самый первый символ прогресс-бара, делаем начальный отступ
            if (first == 0 && $0 ~ /^[# ]/) {
                printf "  "
                first = 1
            }

            # Выводим бар обратно в stderr с возвратом каретки и отступом
            printf "%s\r  ", $0
            fflush()
        }
        END {
            # Если выполнение закончилось, принудительно сбрасываем каретку
            # в самый левый край (\r), чтобы стереть паразитный отступ для caller-скрипта
            printf "\r"
            fflush()
        }' >&2
    }

    # Проверяем контекст: если вывод в /dev/null или это HEAD-запрос (-I), то это проверка (probe)
    _is_probe=0
    for _arg in "$@"; do
        [ "$_arg" = "/dev/null" ] || [ "$_arg" = "-I" ] && _is_probe=1 && break
    done

    if [ "$_is_probe" = "0" ]; then
        # Режим скачивания (fetch_with_mirrors)
        # Код возврата curl снимаем через отдельный дескриптор: $? после пайпа
        # вернул бы код awk из indent_stderr_live, а не curl, из-за чего любой
        # сетевой сбой выглядел бы как успех. pipefail в POSIX sh недоступен.
        exec 3>&1
        if [ "${XKEEN_TIMEOUT_OFF:-}" = "1" ]; then
            _curl_rc=$( { { COLUMNS=72 curl -# --connect-timeout 10 "$@" 2>&1 1>&3; echo $? >&4; } | indent_stderr_live; } 4>&1 )
        else
            _curl_rc=$( { { COLUMNS=72 curl -# --connect-timeout 10 -m 180 "$@" 2>&1 1>&3; echo $? >&4; } | indent_stderr_live; } 4>&1 )
        fi
        exec 3>&-

        return "${_curl_rc:-1}"
    else
        # Режим проверки доступности (probe_with_mirrors / test_github)
        if [ "${XKEEN_TIMEOUT_OFF:-}" = "1" ]; then
            curl --connect-timeout 10 "$@"
        else
            curl --connect-timeout 10 -m 180 "$@"
        fi
    fi
}

# Функция проверки IPv6
check_ipv6_active() {
    [ -r /proc/net/if_inet6 ] || return 1
    awk '
        $4 == "20" {
            name = $6
            if (name ~ /^ezcfg0$/ || name ~ /^t2s/) next
            found = 1
        }
        END { exit !found }
    ' /proc/net/if_inet6
}

# Настройки балансировки по скорости (.xkeen.xray.speed_balancer.*).
# Вызывается по требованию из модуля -sb, а не глобально: несвязанным командам
# xkeen лишний разбор xkeen.json не нужен. Значения по умолчанию — рабочие,
# файл настроек не обязателен.
speed_balancer_settings() {
    sb_enabled="false"
    sb_log_enabled="true"
    sb_interval="15"
    sb_hysteresis="25"
    sb_balancer="balancer"
    sb_maxtime="8"
    # 10 МБ: endpoint Cloudflare __down отдаёт 403 на запрос больше ~50 МБ
    sb_test_url="https://speed.cloudflare.com/__down?bytes=10000000"
    # Имена файлов конфигурации Xray переопределяемы: ядро генерирует их с этими
    # именами, но нигде их не enforce'ит — у пользователя раскладка может отличаться.
    sb_routing_file="$xray_conf_dir/05_routing.json"
    sb_outbounds_file="$xray_conf_dir/04_outbounds.json"

    if [ -f "$xkeen_config" ] && command -v jq >/dev/null 2>&1; then
        local json_clean
        json_clean=$(strip_json_comments "$xkeen_config")

        local v
        v=$(printf '%s' "$json_clean" | jq -r '.xkeen.xray.speed_balancer.enabled // empty' 2>/dev/null)
        [ "$v" = "true" ] && sb_enabled="true"

        # Логирование замеров/переключений можно отключить (.xray.speed_balancer.log:
        # false) — по умолчанию включено. Лог и так усечён до 200 строк, но кому-то
        # он не нужен вовсе (запрос из issue #103). Читаем БЕЗ `// empty`: для
        # булева false оператор // считает его пустым и вернул бы empty, из-за чего
        # log:false никогда бы не срабатывал. Отсутствующий ключ даёт "null".
        v=$(printf '%s' "$json_clean" | jq -r '.xkeen.xray.speed_balancer.log' 2>/dev/null)
        [ "$v" = "false" ] && sb_log_enabled="false"

        v=$(printf '%s' "$json_clean" | jq -r '.xkeen.xray.speed_balancer.interval // empty' 2>/dev/null)
        [ -n "$v" ] && [ "$v" -gt 0 ] 2>/dev/null && sb_interval="$v"

        v=$(printf '%s' "$json_clean" | jq -r '.xkeen.xray.speed_balancer.hysteresis // empty' 2>/dev/null)
        [ -n "$v" ] && [ "$v" -ge 0 ] 2>/dev/null && sb_hysteresis="$v"

        v=$(printf '%s' "$json_clean" | jq -r '.xkeen.xray.speed_balancer.balancer // empty' 2>/dev/null)
        [ -n "$v" ] && sb_balancer="$v"

        v=$(printf '%s' "$json_clean" | jq -r '.xkeen.xray.speed_balancer.max_time // empty' 2>/dev/null)
        [ -n "$v" ] && [ "$v" -gt 0 ] 2>/dev/null && sb_maxtime="$v"

        v=$(printf '%s' "$json_clean" | jq -r '.xkeen.xray.speed_balancer.test_url // empty' 2>/dev/null)
        [ -n "$v" ] && sb_test_url="$v"

        # Имена файлов задаются базовыми — каталог остаётся xray_conf_dir.
        v=$(printf '%s' "$json_clean" | jq -r '.xkeen.xray.speed_balancer.routing_file // empty' 2>/dev/null)
        [ -n "$v" ] && sb_routing_file="$xray_conf_dir/$v"

        v=$(printf '%s' "$json_clean" | jq -r '.xkeen.xray.speed_balancer.outbounds_file // empty' 2>/dev/null)
        [ -n "$v" ] && sb_outbounds_file="$xray_conf_dir/$v"
    fi
}

# Отображаемое имя ядра проксирования: xray -> Xray, mihomo -> Mihomo
# Результат записывается в core_title. Сама переменная name_client остаётся
# строчной: она используется как имя процесса и бинарника (pidof, killall, grep)
# Для неизвестного значения core_title равен переданной строке
set_core_title() {
    case "$1" in
        xray)   core_title="Xray" ;;
        mihomo) core_title="Mihomo" ;;
        *)      core_title="$1" ;;
    esac
}
