#!/bin/sh
# Наборы ipset с дополнительными флагами (comment/counters/timeout):
# `ipset create NAME ... -exist` на существующем наборе с другими опциями
# возвращает ошибку, поэтому создавать набор нужно только при его отсутствии.
set -u

root=${ROOT:-/repo}
work=$(mktemp -d) || exit 1
trap 'rm -rf "$work"' EXIT INT TERM
pass=0
fail=0
check() {
    if [ "$2" = "$3" ]; then
        printf 'OK   %s\n' "$1"
        pass=$((pass + 1))
    else
        printf 'FAIL %s: expected [%s], got [%s]\n' "$1" "$3" "$2"
        fail=$((fail + 1))
    fi
}

init_src="$root/scripts/_xkeen/02_install/07_install_register/04_register_init.sh"
geo_src="$root/scripts/_xkeen/02_install/05_install_geoipset.sh"
extract() {
    awk -v name="$1() {" '$0 == name { on=1 } on { print } on && /^}/ { exit }' "$2"
}
extract_indented() {
    awk -v name="    $1() {" '$0 == name { on=1 } on { print } on && /^    }$/ { exit }' "$2"
}
eval "$(extract load_user_ipset_family "$init_src")"
eval "$(extract load_user_ipset "$init_src")"
eval "$(extract load_geoipset "$geo_src")"
eval "$(extract_indented add_ipset_exclude "$init_src")"
eval "$(extract_indented add_geo_exclude "$init_src")"

existing="$work/existing"
calls="$work/ipset.calls"
batch="$work/ipset.batch"
ipt_calls="$work/ipt.calls"
: > "$existing"
: > "$calls"
: > "$batch"
: > "$ipt_calls"

# Заглушка ipset v7.x: list находит существующий набор, а create -exist на
# нём падает, как на реальном ipset с флагами.
ipset() {
    printf '%s\n' "$*" >> "$calls"
    case "$1" in
        list)
            grep -Fqx "$3" "$existing"
            ;;
        create)
            if grep -Fqx "$2" "$existing"; then
                printf 'ipset: set %s already exists with different flags\n' "$2" >&2
                return 1
            fi
            printf '%s\n' "$2" >> "$existing"
            ;;
        restore)
            cat >> "$batch"
            ;;
        save)
            grep -E "^add $2 " "$batch" 2>/dev/null || :
            ;;
        flush|swap|destroy)
            return 0
            ;;
        *)
            return 0
            ;;
    esac
}
ipt() {
    printf '%s\n' "$*" >> "$ipt_calls"
    return 0
}
reset_stubs() {
    : > "$calls"
    : > "$batch"
    : > "$ipt_calls"
}

list_file="$work/list"
printf '192.0.2.0/24\n' > "$list_file"

# 1. load_user_ipset_family не пересоздаёт существующий набор с флагами.
reset_stubs
printf 'geo_exclude\n' > "$existing"
load_user_ipset_family geo_exclude inet '[0-9./]+' "$list_file" >/dev/null 2>&1
check 'load_user_ipset_family succeeds for flagged existing set' "$?" 0
check 'existing set is not recreated' "$(grep -c '^create geo_exclude ' "$calls")" 0
check 'existing set receives swap' "$(grep -c '^swap geo_exclude geo_exclude_tmp$' "$batch")" 1
check 'existing set receives new entries' "$(grep -c '^add geo_exclude_tmp 192.0.2.0/24$' "$batch")" 1

# 2. Ошибка grep (не только отсутствие совпадений) не должна приводить к swap.
reset_stubs
load_user_ipset_family geo_test inet '[' "$list_file" >/dev/null 2>&1
check 'grep error fails the load' "$?" 1
check 'grep error cannot swap' "$(grep -c '^swap ' "$batch")" 0

# 3. Пустой файл исключений очищает существующие наборы, не пересоздавая их.
: > "$existing"
printf 'user_exclude\nuser_exclude6\ngeo_override\ngeo_override6\n' >> "$existing"
empty_exclude="$work/ip_exclude.lst"
: > "$empty_exclude"
file_ip_exclude="$empty_exclude"
ru_override="$work/no_override.lst"
iptables_supported=true
ip6tables_supported=true
reset_stubs
load_user_ipset >/dev/null 2>&1
check 'load_user_ipset succeeds for empty exclude file' "$?" 0
check 'existing user_exclude is flushed' "$(grep -Fxc 'flush user_exclude' "$calls")" 1
check 'existing user_exclude6 is flushed' "$(grep -Fxc 'flush user_exclude6' "$calls")" 1
check 'existing geo_override is flushed' "$(grep -Fxc 'flush geo_override' "$calls")" 1
check 'existing geo_override6 is flushed' "$(grep -Fxc 'flush geo_override6' "$calls")" 1
check 'user_exclude is not recreated' "$(grep -c '^create user_exclude ' "$calls")" 0
check 'user_exclude6 is not recreated' "$(grep -c '^create user_exclude6 ' "$calls")" 0
check 'geo_override is not recreated' "$(grep -c '^create geo_override ' "$calls")" 0
check 'geo_override6 is not recreated' "$(grep -c '^create geo_override6 ' "$calls")" 0

# 4. add_ipset_exclude добавляет RETURN-правила для существующего набора с флагами.
: > "$existing"
printf 'user_exclude\n' >> "$existing"
family=iptables
chain=XKEEN_TEST
comment=
_xk_sets_done=
reset_stubs
add_ipset_exclude user_exclude hash:net
check 'add_ipset_exclude succeeds for flagged existing set' "$?" 0
check 'user_exclude is not recreated by add_ipset_exclude' "$(grep -c '^create user_exclude ' "$calls")" 0
check 'add_ipset_exclude inserts dst RETURN rule' "$(grep -Fc -- '-m set --match-set user_exclude dst' "$ipt_calls")" 1
check 'add_ipset_exclude inserts src RETURN rule' "$(grep -Fc -- '-m set --match-set user_exclude src' "$ipt_calls")" 1

# 5. add_geo_exclude не пересоздаёт geo_exclude/geo_override с флагами.
: > "$existing"
printf 'geo_exclude\ngeo_override\n' >> "$existing"
_xk_sets_done=
reset_stubs
add_geo_exclude
check 'add_geo_exclude succeeds for flagged existing sets' "$?" 0
check 'geo_exclude is not recreated' "$(grep -c '^create geo_exclude ' "$calls")" 0
check 'geo_override is not recreated' "$(grep -c '^create geo_override ' "$calls")" 0
check 'add_geo_exclude inserts geo RETURN rule' "$(grep -Fc -- '-m set --match-set geo_exclude dst -m set ! --match-set geo_override dst' "$ipt_calls")" 1

# 6. load_geoipset (05_install_geoipset.sh) обновляет существующий набор с флагами.
: > "$existing"
printf 'geo_exclude\n' >> "$existing"
rundir="$work/rundir"
mkdir -p "$rundir"
_xkeen_secure_rundir() {
    printf '%s' "$rundir"
}
reset_stubs
load_geoipset geo_exclude "$list_file" inet >/dev/null 2>&1
check 'load_geoipset succeeds for flagged existing set' "$?" 0
check 'load_geoipset does not recreate existing set' "$(grep -c '^create geo_exclude ' "$calls")" 0
check 'load_geoipset swaps refreshed tmp' "$(grep -Fxc 'swap geo_exclude geo_exclude_tmp' "$calls")" 1
check 'load_geoipset restores entries into tmp' "$(grep -c '^add geo_exclude_tmp 192.0.2.0/24$' "$batch")" 1

printf '\n=== passed: %s, failed: %s ===\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
