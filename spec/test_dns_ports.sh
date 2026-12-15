#!/bin/sh
# Проверка порта DNS (port_dns) и порта AdGuard Home (aghport) в
# 04_register_init.sh:
#   - _is_valid_dns_port: 1..65535, только цифры, без ведущего нуля;
#   - sanitize_dns_ports: некорректное значение заменяется на 53, но только
#     для используемых портов (port_dns - при file_dns=true и proxy_dns=on,
#     aghport - при aghfix=on);
#   - port_dns попадает в netfilter-хук значением, а не литералом, и нигде в
#     хуке/resolve_user_policies не осталось жёсткого 53.
# Функции извлекаются по образцу spec/test_register_init_pure.sh.

FILE=${FILE:-/repo/scripts/_xkeen/02_install/07_install_register/04_register_init.sh}

pass=0; fail=0
check() {
    if [ "$2" = "$3" ]; then
        printf 'OK   %s\n' "$1"; pass=$((pass+1))
    else
        printf 'FAIL %s\n       ожидалось [%s]\n       получено  [%s]\n' "$1" "$3" "$2"; fail=$((fail+1))
    fi
}

extract_top() {
    awk -v n="$1" '$0 == n "() {" { c=1 } c { print; if ($0 == "}") exit }' "$FILE"
}
extract_hook() {
    awk -v n="$1" '$0 == "    " n "() {" { c=1 } c { sub(/^    /, ""); print; if ($0 == "}") exit }' "$FILE"
}

WORK=$(mktemp -d) || exit 1
trap 'rm -rf "$WORK"' EXIT INT TERM

eval "$(extract_top _is_valid_dns_port)"
eval "$(extract_top _sanitize_dns_port)"
eval "$(extract_top sanitize_dns_ports)"
check "функции проверки найдены в $FILE" \
    "$(type _is_valid_dns_port >/dev/null 2>&1 && type _sanitize_dns_port >/dev/null 2>&1 && type sanitize_dns_ports >/dev/null 2>&1 && echo yes || echo no)" yes

# --- _is_valid_dns_port ----------------------------------------------------
v() { if _is_valid_dns_port "$2"; then got=valid; else got=invalid; fi; check "порт [$2]: $1" "$got" "$3"; }
v "стандартный"            53     valid
v "нестандартный"          5353   valid
v "минимум"                1      valid
v "максимум"               65535  valid
v "больше максимума"       65536  invalid
v "слишком длинный"        123456 invalid
v "ноль"                   0      invalid
v "ведущий ноль (octal)"   053    invalid
v "пустая строка"          ""     invalid
v "буквы"                  abc    invalid
v "отрицательный"          -1     invalid
v "с пробелом"             "5 3"  invalid
v "научная запись"         1e3    invalid

# --- sanitize_dns_ports: какие порты проверяются ---------------------------
WARN=0
log_router() { WARN=$((WARN+1)); }
t() { # имя file_dns proxy_dns aghfix port_dns aghport -> ожидаемые port_dns/aghport/число предупреждений
    file_dns=$2; proxy_dns=$3; aghfix=$4; port_dns=$5; aghport=$6; WARN=0
    sanitize_dns_ports
    check "$1" "$port_dns/$aghport/$WARN" "$7/$8/$9"
}
t "корректные значения не меняются"                        true  on  on  5353 5353 5353 5353 0
t "port_dns некорректен, перехват DNS активен -> 53"       true  on  off abc  5353 53   5353 1
t "port_dns некорректен, file_dns=false -> не проверяется" false on  off abc  5353 abc  5353 0
t "port_dns некорректен, proxy_dns=off -> не проверяется"  true  off off abc  5353 abc  5353 0
t "aghport некорректен, aghfix=on -> 53"                   false off on  5353 abc  5353 53   1
t "aghport некорректен, aghfix=off -> не проверяется"      false off off 5353 abc  5353 abc  0
t "оба некорректны и оба активны -> оба 53"                true  on  on  abc  0    53   53   2
t "пустые значения -> 53"                                  true  on  on  ""   ""   53   53   2
t "ведущий ноль -> 53"                                     true  on  on  053  053  53   53   2
t "65536 -> 53"                                            true  on  on  65536 65536 53 53   2

# значение с метасимволами shell не должно исполняться
file_dns=true; proxy_dns=on; aghfix=on; WARN=0
port_dns="1;touch $WORK/pwned"; aghport='$(touch '"$WORK"'/pwned2)'
sanitize_dns_ports
check "метасимволы в port_dns/aghport не исполняются" \
    "$([ ! -e "$WORK/pwned" ] && [ ! -e "$WORK/pwned2" ] && echo safe || echo executed) $port_dns/$aghport" "safe 53/53"

# --- порядок: проверка идёт после вычисления file_dns ----------------------
l_file=$(grep -n '^\[ "\$1" = "stop" \] || file_dns=\$(check_dns_config)$' "$FILE" | cut -d: -f1)
l_san=$(grep -n '^\[ "\$1" = "stop" \] || sanitize_dns_ports$' "$FILE" | cut -d: -f1)
check "вызов sanitize_dns_ports стоит после вычисления file_dns" \
    "$([ -n "$l_file" ] && [ -n "$l_san" ] && [ "$l_san" -gt "$l_file" ] && echo yes || echo no)" yes

# --- хук: port_dns передаётся значением и нигде не осталось литерала 53 -----
check "inject_var port_dns передаёт значение, а не литерал" \
    "$(grep -cxF '    inject_var port_dns "$port_dns"' "$FILE")" 1
check "inject_var aghport передаёт значение" \
    "$(grep -cxF '    inject_var aghport "$aghport"' "$FILE")" 1
check "в add_exclude_rule нет жёсткого --dport 53" \
    "$(extract_hook add_exclude_rule | grep -c -- '--dport 53')" 0
check "в add_exclude_rule используется --dport \$port_dns" \
    "$(extract_hook add_exclude_rule | grep -c -- '--dport $port_dns')" 7
check "в resolve_user_policies нет жёсткого порта 53" \
    "$(extract_top resolve_user_policies | grep -c -e ',53,' -e '"53,')" 0
check "в формировании port_donor нет жёсткого 53" \
    "$(grep -c 'port_donor="53,' "$FILE")" 0

printf '\n=== пройдено: %s, провалено: %s ===\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
