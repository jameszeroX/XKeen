# Общий lock записи crontab. Вызывать только внутри подоболочки ( ... ):
# снятие выполняется по trap при выходе из неё.
# Lock лежит в /tmp и не переживает перезагрузку; PID владельца позволяет
# снять lock процесса, убитого без выполнения trap (kill -9).
_xkeen_cron_lock() {
    _cl_dir="${xkeen_cron_lock_dir:-/tmp/.xkeen-cron.lock}"
    # $$ в подоболочке равен PID родителя, поэтому читаем /proc/self/stat
    read -r _cl_self _ < /proc/self/stat || return 1
    _cl_try=0
    while [ "$_cl_try" -lt 5 ]; do
        if mkdir "$_cl_dir" 2>/dev/null; then
            trap 'rm -rf "$_cl_dir"' EXIT
            trap 'exit 1' HUP INT TERM
            printf '%s\n' "$_cl_self" > "$_cl_dir/pid" || return 1
            return 0
        fi
        _cl_owner=$(cat "$_cl_dir/pid" 2>/dev/null)
        if [ -z "$_cl_owner" ] || ! kill -0 "$_cl_owner" 2>/dev/null; then
            # Снимает только один процесс; PID перечитываем под guard'ом,
            # чтобы не удалить lock, уже занятый новым владельцем.
            if mkdir "$_cl_dir.reap" 2>/dev/null; then
                # Пауза для владельца, который ещё не успел записать PID
                [ -n "$_cl_owner" ] || sleep 1
                _cl_owner=$(cat "$_cl_dir/pid" 2>/dev/null)
                if [ -z "$_cl_owner" ] || ! kill -0 "$_cl_owner" 2>/dev/null; then
                    rm -rf "$_cl_dir"
                fi
                rmdir "$_cl_dir.reap"
            fi
        fi
        _cl_try=$((_cl_try + 1))
        sleep 1
    done
    echo "  crontab занят другим процессом, повторите команду" >&2
    return 1
}
