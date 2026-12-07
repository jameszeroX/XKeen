#!/bin/sh
# choice_menu: два пункта (1/0) остаются совместимыми, три пункта (1/2/0) возвращают 0/2/1
root=${ROOT:-/repo}
pass=0
fail=0
check() {
    if [ "$2" = "$3" ]; then
        printf 'OK   %s\n' "$1"; pass=$((pass + 1))
    else
        printf 'FAIL %s: expected [%s], got [%s]\n' "$1" "$3" "$2"; fail=$((fail + 1))
    fi
}
extract() {
    awk -v name="$1" '$0 == name "() {" { on=1 } on { print } on && /^}/ { exit }' "$2"
}
red=""
reset=""
input_file="$root/scripts/_xkeen/04_tools/05_tools_choice/04_choice_input.sh"
eval "$(extract choice_menu "$input_file")"
xkeen_file="$root/scripts/_xkeen/04_tools/05_tools_choice/02_choice_xkeen.sh"
eval "$(extract choice_redownload_xkeen "$xkeen_file")"

# rc <input> <args...>: код возврата choice_menu при заданном вводе
rc() {
    _in="$1"; shift
    ( printf '%b' "$_in" | choice_menu "$@" >/dev/null 2>&1; echo $? )
}
menu_out() {
    _in="$1"; shift
    printf '%b' "$_in" | choice_menu "$@" 2>&1
}

# Два пункта (обратная совместимость)
check '2-opt: 1 -> 0'              "$(rc '1\n' T Да Нет)" 0
check '2-opt: 0 -> 1'              "$(rc '0\n' T Да Нет)" 1
check '2-opt: EOF -> 1'            "$(rc '' T Да Нет)" 1
check '2-opt: 2 rejected, then 1'  "$(rc '2\n1\n' T Да Нет)" 0
check '2-opt: 2 rejected, then 0'  "$(rc '2\n0\n' T Да Нет)" 1
check '2-opt: no item 2 shown'     "$(menu_out '0\n' T Да Нет | grep -c '2\.')" 0

# Три пункта
check '3-opt: 1 -> 0'              "$(rc '1\n' T A B Отмена)" 0
check '3-opt: 2 -> 2'              "$(rc '2\n' T A B Отмена)" 2
check '3-opt: 0 -> 1'              "$(rc '0\n' T A B Отмена)" 1
check '3-opt: EOF -> 1'            "$(rc '' T A B Отмена)" 1
check '3-opt: 3 rejected, then 2'  "$(rc '3\n2\n' T A B Отмена)" 2
check '3-opt: item 2 shown'        "$(menu_out '0\n' T A B Отмена | grep -c '2\. B')" 1
check '3-opt: item 0 is Отмена'    "$(menu_out '0\n' T A B Отмена | grep -c '0\. Отмена')" 1

# choice_redownload_xkeen
yellow=""
run_redl() { ( printf '%b' "$1" | { choice_redownload_xkeen >/dev/null 2>&1; echo "rc=$? v=[$redownload_xkeen]"; } ); }
check 'redownload: 1 -> internet'  "$(run_redl '1\n')" 'rc=0 v=[yes]'
check 'redownload: 2 -> local'     "$(run_redl '2\n')" 'rc=0 v=[]'
check 'redownload: 0 -> cancel'    "$(run_redl '0\n' | grep -c 'rc=')" 0
check 'redownload: EOF -> cancel'  "$(run_redl '' | grep -c 'rc=')" 0

printf '\n=== passed: %s, failed: %s ===\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
