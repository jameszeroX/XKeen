#!/bin/sh
# Копия маршрутов политики в таблицу TProxy: многопутевые маршруты (nexthop).
# shellcheck disable=SC2034,SC2329

REPO="${XKEEN_REPO:-/repo}"
[ -d "$REPO/scripts" ] || REPO="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$REPO/scripts/_xkeen/02_install/07_install_register/04_register_init.sh"

pass=0; fail=0
check() {
    if [ "$2" = "$3" ]; then
        printf 'OK   %s\n' "$1"; pass=$((pass + 1))
    else
        printf 'FAIL %s\n       ожидалось [%s]\n       получено  [%s]\n' "$1" "$3" "$2"; fail=$((fail + 1))
    fi
}

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

fn=$(awk '/^    configure_route\(\) \{$/ {p=1} p {print} p && /^    }$/ {exit}' "$SRC")
[ -n "$fn" ] || { echo "FAIL configure_route не найдена"; exit 1; }
eval "$fn"

# Таблицы лежат в файлах в виде "ip -o": переносы строк заменены на "\".
# Без -o вывод разворачивается в несколько строк, как у настоящего ip.
ip() {
    oneline=0
    [ "$1" = "-o" ] && { oneline=1; shift; }
    shift
    case "$1 $2" in
        "rule show") cat "$WORK/rules" ;;
        "rule del") : > "$WORK/rules" ;;
        "rule add") echo "100: from all fwmark $4 lookup $6" >> "$WORK/rules" ;;
        "route flush") echo flush >> "$WORK/flushes"; : > "$WORK/table_$4" ;;
        "route show")
            [ "$3" = "table" ] || { grep '^default' "$WORK/table_main"; return; }
            if [ "$oneline" = 1 ]; then
                cat "$WORK/table_$4"
            else
                tr '\\' '\n' < "$WORK/table_$4"
            fi
            ;;
        "route add")
            shift 2
            if [ "$1" = "local" ]; then
                echo "local default dev lo scope host " >> "$WORK/table_$6"
                return 0
            fi
            table=$2; shift 2
            # Настоящий ip отвергает nexthop без префикса и префикс без пути.
            case "$*" in
                nexthop*|*\\*) return 255 ;;
                *" dev "*) ;;
                *) return 2 ;;
            esac
            printf '%s \n' "$*" | sed 's/ nexthop / \\\tnexthop /g' >> "$WORK/table_$table"
            ;;
        *) return 1 ;;
    esac
}
sleep() { :; }

mode_proxy=TProxy mode_proxy_full="" policy_mark="" allow_noisp=off
table_id=111 table_mark=0x111 _xkeen_rundir="$WORK"

reset_tables() {
    : > "$WORK/rules"; : > "$WORK/table_111"; : > "$WORK/flushes"
    printf '%b' "$1" > "$WORK/table_main"
}

reset_tables 'default \\\\\tnexthop via 10.1.0.2 dev eth2 weight 1 \\\\\tnexthop via 10.2.0.2 dev eth3 weight 1 \n192.168.1.0/24 dev br0 scope link \n'
configure_route 4
check "многопутевой default: успех" "$?" 0
check "многопутевой default: скопирована только локальная сеть" \
    "$(grep -vc '^local default' "$WORK/table_111") $(grep -c '^192.168.1.0/24' "$WORK/table_111")" "1 1"
configure_route 4
check "многопутевой default: повтор успешен" "$?" 0
check "многопутевой default: повтор не сбрасывает таблицу" "$(grep -c flush "$WORK/flushes")" 1

reset_tables 'default via 10.1.0.2 dev eth2 \n172.16.0.0/16 \\\\\tnexthop via 10.1.0.2 dev eth2 weight 1 \\\\\tnexthop via 10.2.0.2 dev eth3 weight 1 linkdown \n'
configure_route 4
check "многопутевой маршрут: успех" "$?" 0
check "многопутевой маршрут: скопирован с обоими nexthop" \
    "$(grep '^172.16.0.0/16' "$WORK/table_111" | grep -o nexthop | grep -c .)" 2
configure_route 4
check "многопутевой маршрут: повтор не сбрасывает таблицу" "$? $(grep -c flush "$WORK/flushes")" "0 1"

reset_tables 'default via 10.1.0.2 dev eth2 \n172.16.0.0/16 \n'
configure_route 4
check "отказ копирования маршрута по-прежнему возвращается" "$?" 1

printf '\nИтог: OK=%s FAIL=%s\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
