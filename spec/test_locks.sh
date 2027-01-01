#!/bin/sh
# TOCTOU-гонка при реклейме протухшего lock: _acquire_coldstart_guard и
# _acquire_proxy_mutex.
#
# Баг, ради которого написан: обе функции при мёртвом pid делают
# rm -rf lock.d; mkdir lock.d; printf pid; return 0 одной незащищённой
# последовательностью. Если между чтением протухшего pid и rm -rf другой
# процесс успел сделать свой mkdir+printf (легитимный reclaim), текущий
# процесс своим rm -rf сносит ЧУЖОЙ свежесозданный лок и создаёт свой
# поверх — оба получают rc=0 (двойной coldstart / двойной proxy_start).

# Модуль целиком не подключаем (он ходит в RCI роутера): берём ровно
# проверяемые функции из реального файла — тест бьёт по реальному коду.
SRC=${ROOT:-/repo}/scripts/_xkeen/02_install/07_install_register/04_register_init.sh

extract() {
    awk "/^${1}\\(\\) \\{/,/^\\}/" "$SRC"
}

pass=0; fail=0
check() {
    if [ "$2" = "$3" ]; then
        printf 'OK   %s\n' "$1"; pass=$((pass+1))
    else
        printf 'FAIL %s\n       ожидалось [%s]\n       получено  [%s]\n' "$1" "$3" "$2"; fail=$((fail+1))
    fi
}

# Эмулирует двух конкурентов, увидевших один и тот же протухший pid: строит
# из реального тела функции две копии под разными именами (slow/fast) и
# инжектирует sleep сразу после строки чтения протухшего pid — это открывает
# окно гонки ровно там, где до патча нет re-check перед rm -rf. slow уходит
# в sleep, за это время fast успевает полностью завершить reclaim, затем
# slow просыпается и пытается снести (уже чужой) каталог.
#
# $1 = имя функции в файле, $2 = имя lock-каталога (относительно rundir),
# $3 = имя переменной, в которую функция читает протухший pid (_gpid/_mpid)
race_double_acquire_count() {
    fn="$1"; lockdir="$2"; readvar="$3"; n="$4"

    body=$(extract "$fn")
    [ -n "$body" ] || { echo "функция $fn не найдена в $SRC" >&2; echo -1; return; }

    slow_body=$(printf '%s\n' "$body" \
        | sed "1s/^${fn}/slow_${fn}/" \
        | sed "/^ *${readvar}=\\\$(cat /a\\
        sleep 1")
    fast_body=$(printf '%s\n' "$body" | sed "1s/^${fn}/fast_${fn}/")

    eval "$slow_body"
    eval "$fast_body"

    double=0
    i=0
    while [ "$i" -lt "$n" ]; do
        i=$((i + 1))
        xkeen_rundir=$(mktemp -d)
        mkdir "$xkeen_rundir/$lockdir"
        # заведомо мёртвый pid — оба конкурента видят один и тот же
        echo 999999 > "$xkeen_rundir/$lockdir/pid"
        export xkeen_rundir

        ( eval "slow_${fn}"; echo $? > "$xkeen_rundir/slow.rc" ) &
        usleep 300000 2>/dev/null || sleep 0.3
        ( eval "fast_${fn}"; echo $? > "$xkeen_rundir/fast.rc" )
        wait

        wins=0
        [ "$(cat "$xkeen_rundir/slow.rc")" = 0 ] && wins=$((wins + 1))
        [ "$(cat "$xkeen_rundir/fast.rc")" = 0 ] && wins=$((wins + 1))
        [ "$wins" -gt 1 ] && double=$((double + 1))

        rm -rf "$xkeen_rundir"
    done
    echo "$double"
}

N=10
eval "$(extract _xkeen_read_self_pid)"
eval "$(extract _lock_reap)"

d=$(race_double_acquire_count _acquire_coldstart_guard coldstart.lock.d _gpid "$N")
check "coldstart guard: конкурентный reclaim без двойного захвата" "$d/$N" "0/$N"

d=$(race_double_acquire_count _acquire_proxy_mutex proxy.mutex.d _mpid "$N")
check "proxy mutex: конкурентный reclaim без двойного захвата" "$d/$N" "0/$N"

# --- коды возврата не должны были измениться (fail-fast сохранён) ---
eval "$(extract _acquire_proxy_mutex)"
xkeen_rundir=$(mktemp -d)

_acquire_proxy_mutex >/dev/null 2>&1
check "mutex: свежий захват rc=0" "$?" "0"

_acquire_proxy_mutex >/dev/null 2>&1
check "mutex: повторный вызов тем же \$\$ (re-entrant) rc=2" "$?" "2"

sleep 60 &
livepid=$!
rm -rf "$xkeen_rundir/proxy.mutex.d"
mkdir "$xkeen_rundir/proxy.mutex.d"
echo "$livepid" > "$xkeen_rundir/proxy.mutex.d/pid"
_acquire_proxy_mutex >/dev/null 2>&1
check "mutex: живой конкурент — мгновенный отказ rc=1" "$?" "1"
kill "$livepid" 2>/dev/null

rm -rf "$xkeen_rundir/proxy.mutex.d"
mkdir "$xkeen_rundir/proxy.mutex.d"
echo 999999 > "$xkeen_rundir/proxy.mutex.d/pid"
_acquire_proxy_mutex >/dev/null 2>&1
check "mutex: протухший pid без гонки — обычный reclaim rc=0" "$?" "0"

rm -rf "$xkeen_rundir"

# Проверяем медленного сборщика и свежий/старый пустой lock.
for mode in flock mkdir; do
    body=$(extract _lock_reap)
    if [ "$mode" = mkdir ]; then
        body=$(printf '%s\n' "$body" | sed 's/\[ -x "\$_lr_f" \]/false/')
    elif [ ! -x /usr/bin/flock ] && [ ! -x /bin/flock ] && [ ! -x /opt/bin/flock ]; then
        echo 'SKIP flock недоступен'
        continue
    fi
    eval "$body"
    xkeen_rundir=$(mktemp -d) || exit 1
    lock="$xkeen_rundir/x.lock.d"
    mkdir "$lock"
    echo 999999 > "$lock/pid"
    ( rm() { : > "$xkeen_rundir/inside"; sleep 5; command rm "$@"; }; _lock_reap "$lock" 999999 ) &
    job=$!
    tries=0
    while [ ! -e "$xkeen_rundir/inside" ] && [ "$tries" -lt 10 ]; do
        sleep 1
        tries=$((tries + 1))
    done
    if _lock_reap "$lock" 999999; then rc=0; else rc=$?; fi
    check "$mode: второй сборщик не обгоняет медленного" "$rc" 1
    if wait "$job"; then rc=0; else rc=$?; fi
    check "$mode: медленный сборщик снял lock" "$rc" 0
    mkdir "$lock"
    if _lock_reap "$lock" ""; then rc=0; else rc=$?; fi
    check "$mode: свежий lock без pid не отбирается" "$rc:$([ -d "$lock" ] && echo kept)" 1:kept
    touch -t 202001010000 "$lock"
    if _lock_reap "$lock" ""; then rc=0; else rc=$?; fi
    check "$mode: старый lock без pid снимается" "$rc" 0
    rm -rf "$xkeen_rundir"
done
# Coldstart guard: конкурент приходит, когда первый уже проверил владельца,
# но ещё не удалил каталог. Плюс lock без pid: свежий чужой, старый брошен.
eval "$(extract _acquire_coldstart_guard)"
eval "$(extract _release_coldstart_guard)"
eval "$(extract _lock_drop)"
for mode in flock mkdir; do
    body=$(extract _lock_reap)
    if [ "$mode" = mkdir ]; then
        body=$(printf '%s\n' "$body" | sed 's/\[ -x "\$_lr_f" \]/false/')
    elif [ ! -x /usr/bin/flock ] && [ ! -x /bin/flock ] && [ ! -x /opt/bin/flock ]; then
        echo 'SKIP flock недоступен'
        continue
    fi
    eval "$body"
    xkeen_rundir=$(mktemp -d) || exit 1
    lock="$xkeen_rundir/coldstart.lock.d"
    mkdir "$lock"
    echo 999999 > "$lock/pid"
    ( rm() { : > "$xkeen_rundir/inside"; sleep 3; command rm "$@"; }; _acquire_coldstart_guard ) &
    job=$!
    tries=0
    while [ ! -e "$xkeen_rundir/inside" ] && [ "$tries" -lt 10 ]; do
        sleep 1
        tries=$((tries + 1))
    done
    if _acquire_coldstart_guard; then rc=0; else rc=$?; fi
    if wait "$job"; then rc="$rc:0"; else rc="$rc:$?"; fi
    check "$mode: coldstart guard достаётся только первому" "$rc" 1:0
    rm -rf "$lock"
    mkdir "$lock"
    if _acquire_coldstart_guard; then rc=0; else rc=$?; fi
    check "$mode: свежий coldstart lock без pid не отбирается" "$rc" 1
    touch -t 202001010000 "$lock"
    if _acquire_coldstart_guard; then rc=0; else rc=$?; fi
    check "$mode: старый coldstart lock без pid снимается" "$rc:$(cat "$lock/pid")" "0:$$"
    # release прочитал мёртвого владельца, а guard тем временем занял живой.
    echo 999999 > "$lock/pid"
    rm -f "$xkeen_rundir/inside"
    (
        cat() {
            command cat "$@"
            [ -e "$xkeen_rundir/inside" ] || { : > "$xkeen_rundir/inside"; sleep 3; }
        }
        _release_coldstart_guard
    ) &
    job=$!
    tries=0
    while [ ! -e "$xkeen_rundir/inside" ] && [ "$tries" -lt 10 ]; do
        sleep 1
        tries=$((tries + 1))
    done
    echo "$$" > "$lock/pid"
    wait "$job"
    check "$mode: release не сносит guard нового владельца" "$(cat "$lock/pid" 2>/dev/null)" "$$"
    _release_coldstart_guard
    check "$mode: release снимает свой guard" "$([ -d "$lock" ] || echo gone)" gone
    mkdir "$lock"
    echo 999999 > "$lock/pid"
    : > "$xkeen_rundir/coldstart.lock"
    _release_coldstart_guard
    check "$mode: release снимает guard мёртвого владельца" "$([ -d "$lock" ] || [ -e "$xkeen_rundir/coldstart.lock" ] || echo gone)" gone
    rm -rf "$xkeen_rundir"
done

# Автозапуск берёт guard посреди файла: определение ниже вызова дало бы
# "not found", и роутер не поднял бы прокси после аварийно брошенного lock.
defined=$(grep -n '^_lock_reap() {' "$SRC" | cut -d: -f1)
called=$(grep -n '^ *_acquire_coldstart_guard || exit 0' "$SRC" | cut -d: -f1)
check "_lock_reap определён до автозапуска" "$([ "${defined:-999999}" -lt "${called:-0}" ] && echo yes)" yes

xkeen_rundir=$(mktemp -d) || exit 1
lock="$xkeen_rundir/x.lock.d"
mkdir "$lock" "$lock.reap"
echo 999999 > "$lock/pid"
touch -t 202001010000 "$lock.reap"
_lock_reap "$lock" 999999 || :
if _lock_reap "$lock" 999999; then rc=0; else rc=$?; fi
check "mkdir: брошенный .reap восстанавливается" "$rc" 0
# _lock_reap здесь остался в варианте mkdir из последнего прохода цикла.
rm -rf "$xkeen_rundir/coldstart.lock.d"
mkdir "$xkeen_rundir/coldstart.lock.d" "$xkeen_rundir/coldstart.lock.d.reap"
echo 999999 > "$xkeen_rundir/coldstart.lock.d/pid"
touch -t 202001010000 "$xkeen_rundir/coldstart.lock.d.reap"
if _acquire_coldstart_guard; then rc=0; else rc=$?; fi
check "mkdir: брошенный .reap не срывает автозапуск" "$rc" 0
# Guard сняли сразу после неудачного mkdir.
echo 999999 > "$xkeen_rundir/coldstart.lock.d/pid"
(
    mkdir() {
        [ ! -e "$xkeen_rundir/coldstart.lock.d" ] || { rm -rf "$xkeen_rundir/coldstart.lock.d"; return 1; }
        command mkdir "$@"
    }
    _acquire_coldstart_guard
)
check "coldstart guard: снятый во время проверки занимается" "$?" 0
rm -rf "$xkeen_rundir"

printf '\n=== пройдено: %s, провалено: %s ===\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
