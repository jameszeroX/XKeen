#!/bin/sh
# Регрессионные тесты для PR: netfilter, locks, iptables retry, RCI/Mihomo parsing, ports.

REPO="${XKEEN_REPO:-/repo}"
[ -d "$REPO/scripts" ] || REPO="$(cd "$(dirname "$0")/.." && pwd)"

pass=0; fail=0
check() {
    if [ "$2" = "$3" ]; then
        printf 'OK   %s\n' "$1"; pass=$((pass + 1))
    else
        printf 'FAIL %s\n       ожидалось [%s]\n       получено  [%s]\n' "$1" "$3" "$2"; fail=$((fail + 1))
    fi
}

extract_fn() {
    awk "/^${2}\\(\\) \\{/,/^\\}/" "$1"
}

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

INIT_SRC="$REPO/scripts/_xkeen/02_install/07_install_register/04_register_init.sh"
PORTS_SRC="$REPO/scripts/_xkeen/04_tools/01_tools_ports.sh"

# 1. _xkeen_apply_table: retry пересобирает _deletes из свежего iptables-save
d="$WORK/t01"; mkdir -p "$d"
cat > "$d/iptables-save" <<EOF
#!/bin/sh
n=\$(cat "$d/save_cnt" 2>/dev/null || echo 0)
n=\$((n + 1))
echo "\$n" > "$d/save_cnt"
echo "*mangle"
[ "\$n" -eq 1 ] && echo "-A PREROUTING -m comment --comment xkeen_rule -j xkeen"
echo "COMMIT"
EOF
cat > "$d/iptables-restore" <<EOF
#!/bin/sh
body=\$(cat)
if printf '%s\n' "\$body" | grep -q -- '-D PREROUTING'; then
    echo "Bad rule" >&2
    exit 1
fi
exit 0
EOF
chmod +x "$d/iptables-save" "$d/iptables-restore"
rc=$(
    PATH="$d:$PATH"
    iptables_supported="true"; ip6tables_supported="false"
    comment_tag="xkeen_rule"; table_tproxy="mangle"; name_chain="xkeen"
    proxy_router="off"; port_dscp_force_proxy=""; policy_mark_full=""
    _xkeen_table_intact() { return 0; }
    _xkeen_use_divert() { return 1; }
    log_router() { :; }; usleep() { :; }; sleep() { :; }
    _xkeen_v4_mangle_rules="-A PREROUTING -j xkeen
"
    eval "$(awk '/^    _xkeen_apply_table\(\) \{/,/^    \}/' "$INIT_SRC")"
    _xkeen_apply_table iptables mangle _xkeen_v4_mangle_rules
    echo $?
)
check "_xkeen_apply_table: retry пересобирает _deletes и проходит" "$rc:$(cat "$d/save_cnt")" "0:2"

# Incomplete save output must never reach restore as a valid snapshot.
printf '%s\n' '#!/bin/sh' 'echo "*nat"' 'exit 1' > "$d/iptables-save"
printf '%s\n' '#!/bin/sh' 'cat > "$capture"' > "$d/iptables-restore"
rc=$(
    PATH="$d:$PATH"
    usleep() { :; }
    export capture="$d/restore"
    comment_tag=xkeen_rule; name_chain=xkeen; iptables_supported=true
    table_tproxy=mangle; table_redirect=nat; mode_proxy=Hybrid; mode_proxy_full=Other
    proxy_router=off; rules='-A PREROUTING -j xkeen'
    _xkeen_use_divert() { return 1; }
    log_router() { :; }
    iptables() {
        case "$*" in
            '-w -t nat -nL --line-numbers')
                printf '%s\n' 'Chain PREROUTING (policy ACCEPT)' '1 NDM ndmmark' \
                    '2 xkeen tcp /* xkeen_rule */' 'Chain OUTPUT (policy ACCEPT)' ;;
            '-w -t nat -S PREROUTING 2')
                if [ ! -f "$d/retried" ]; then touch "$d/retried"; return 1; fi
                echo '-A PREROUTING -m comment --comment xkeen_rule -j xkeen' ;;
            '-w -t nat -nL PREROUTING') echo "$target tcp /* xkeen_rule */" ;;
            '-w -t nat -S xkeen') printf '%s\n' '-N xkeen' '-A xkeen -j RETURN' ;;
            *) return 1 ;;
        esac
    }
    eval "$(extract_fn "$INIT_SRC" _xkeen_tagged_snapshot)"
    eval "$(awk '/^    _xkeen_(apply_table|table_intact)\(\) \{/,/^    \}/' "$INIT_SRC")"
    _xkeen_apply_table iptables nat rules || exit 1
    target=RETURN
    _xkeen_table_intact iptables nat && exit 1
    target=xkeen
    _xkeen_table_intact iptables nat && echo ok
)
check "ndmmark fallback and real jump detection" "$rc" ok
check "restore removes previous tagged jump" "$(grep -c '^-D PREROUTING ' "$d/restore")" 1

# 2. _xkeen_apply возвращает ошибку при отказе _xkeen_apply_table
rc=$(
    iptables_supported="true"; ip6tables_supported="true"
    _xkeen_apply_table() { return 1; }
    eval "$(awk '/^    _xkeen_apply\(\) \{/,/^    \}/' "$INIT_SRC")"
    _xkeen_apply; echo $?
)
check "_xkeen_apply: пробрасывает ошибку _xkeen_apply_table" "$rc" "1"

# 3. get_port_redirect (Mihomo) игнорирует redir-port: 0 и берёт listeners
d="$WORK/t03"; mkdir -p "$d"
: > "$d/config.yaml"
port=$(
    name_client="mihomo"; mihomo_config="$d/config.yaml"
    yq() { case "$1" in *redir-port*) echo "0" ;; *listeners*) echo "61219" ;; esac; }
    eval "$(extract_fn "$INIT_SRC" get_port_redirect)"
    get_port_redirect
)
check "get_port_redirect: игнорирует redir-port: 0 и берёт listeners" "$port" "61219"

# 4. load_user_ipset загружает ru_exclude_override.lst без ip_exclude.lst
d="$WORK/t04"; mkdir -p "$d"
echo "8.8.8.8/32" > "$d/ru_exclude_override.lst"
called=$(
    file_ip_exclude="$d/no_ip_exclude.lst"; ru_override="$d/ru_exclude_override.lst"
    iptables_supported="true"; ip6tables_supported="false"
    load_user_ipset_family() { echo "$1"; }
    eval "$(extract_fn "$INIT_SRC" load_user_ipset)"
    load_user_ipset
)
check "load_user_ipset: загружает geo_override без ip_exclude.lst" "$called" "geo_override"

# 5. add_ports_donor предупреждает о конфликте с port_exclude.lst даже при пустом port_proxying.lst
d="$WORK/t05"; mkdir -p "$d"
: > "$d/port_proxying.lst"; echo "443" > "$d/port_exclude.lst"
warn=$(
    file_port_proxying="$d/port_proxying.lst"; file_port_exclude="$d/port_exclude.lst"
    green=""; red=""; yellow=""; reset=""
    . "$PORTS_SRC"
    add_ports_donor 80 443 2>&1 | grep -c "Внимание"
)
check "add_ports_donor: предупреждает о конфликте с port_exclude.lst" "$warn" "1"

# 6. add_prerouting: Hybrid/mangle ставит -p udp на jump в xkeen
d="$WORK/t06"; mkdir -p "$d"
(
    mode_proxy="Hybrid"; networks="tcp udp"; table="mangle"; family="iptables"
    iptables_supported="true"; ip6tables_supported="false"
    name_chain="xkeen"; policy_mark="0x1"; port_donor=""; port_exclude=""
    dscp_proxy=""; proxy_router="off"; user_policies=""; comment="-m comment --comment xkeen_rule"
    _xkeen_use_divert() { return 1; }
    ipt() { printf '%s\n' "$*" >> "$d/hybrid.log"; }
    eval "$(awk '/^    add_prerouting\(\) \{/,/^    \}/' "$INIT_SRC")"
    add_prerouting iptables mangle
)
has_p_udp=$(grep -c -- '-p udp' "$d/hybrid.log")
check "add_prerouting: Hybrid/mangle ставит -p udp на jump в xkeen" "$has_p_udp" "1"

# 7. jq-проверки RCI (выполняются при наличии jq)
if command -v jq >/dev/null 2>&1; then
    mark=$(
        api_policy_json='[{"description":null,"mark":"01"},{"description":"xkeen","mark":"02"}]'
        eval "$(extract_fn "$INIT_SRC" get_policy_mark)"
        get_policy_mark "xkeen"
    )
    check "get_policy_mark: не падает на description: null" "$mark" "0x02"

    ports=$(
        api_static_json='[{"port":80},{"port":443},{"port":8080},{"protocol":"gre"}]'
        eval "$(extract_fn "$INIT_SRC" get_api_exclude_ports)"
        get_api_exclude_ports
    )
    check "get_api_exclude_ports: фильтрует integer 80/443 и записи без .port" "$ports" "8080"
fi

# 8. Замки различают повторный захват и конкуренцию из фонового subshell.
for fn in _lock_reap _lock_drop _xkeen_read_self_pid _acquire_proxy_mutex _release_proxy_mutex _acquire_nf_lock _release_nf_lock; do
    eval "$(extract_fn "$INIT_SRC" "$fn")"
done
usleep() { :; }
for lock in proxy_mutex nf_lock; do
    xkeen_rundir="$WORK/$lock"
    mkdir "$xkeen_rundir"
    case "$lock" in
        proxy_mutex) pidfile="$xkeen_rundir/proxy.mutex.d/pid" ;;
        nf_lock) pidfile="$xkeen_rundir/netfilter.lock.d/pid" ;;
    esac

    "_acquire_$lock"
    check "$lock: захват в основном shell" "$?" 0
    check "$lock: записан PID основного shell" "$(cat "$pidfile")" "$$"
    "_acquire_$lock"
    check "$lock: повторный захват в основном shell" "$?" 2
    (
        "_acquire_$lock"
        printf '%s\n' "$?" > "$xkeen_rundir/contender"
    ) &
    wait "$!"
    check "$lock: фоновый subshell видит занятый замок" "$(cat "$xkeen_rundir/contender")" 1
    check "$lock: конкурент сохранил владельца" "$(cat "$pidfile")" "$$"
    "_release_$lock"

    (
        "_acquire_$lock"
        acquired=$?
        owner=$(cat "$pidfile")
        kill -0 "$owner" 2>/dev/null
        alive=$?
        "_acquire_$lock"
        repeated=$?
        "_release_$lock"
        printf '%s\n' "$acquired:$owner:$alive:$repeated" > "$xkeen_rundir/background"
    ) &
    job=$!
    wait "$job"
    check "$lock: фоновый subshell записал свой живой PID и повторно захватил замок" \
        "$(cat "$xkeen_rundir/background")" "0:$job:0:2"
    [ ! -e "$pidfile" ]
    check "$lock: замок освобождён после повторного захвата" "$?" 0
done

printf '\n=== пройдено: %s, провалено: %s ===\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
