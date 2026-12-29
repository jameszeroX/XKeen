#!/bin/sh
set -eu
root=${ROOT:-/repo}
src="$root/scripts/_xkeen/02_install/07_install_register/04_register_init.sh"
eval "$(awk '/^_run_user_hook\(\) \{/,/^}/' "$src")"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
xkeen_config=$work/config
name_client=mihomo
mode_proxy=Hybrid
_xkeen_cached_json() { printf '%s' "$_xkeen_json_cache"; }
log_router() { echo "$1" >"$work/skipped"; }
cat > "$work/event" <<'HOOK'
#!/bin/sh
echo "$1:$XKEEN_EVENT:$XKEEN_REASON:$XKEEN_CORE:$XKEEN_MODE" >> "$0.log"
HOOK
chmod 700 "$work/event"
ln -s "$work/event" "$work/link"
jq -n --arg p "$work/event" --arg s "$work/link" '{xkeen:{hooks:{on_failure:$p,on_killswitch:$p,post_start:$s}}}' >"$xkeen_config"
_xkeen_json_cache=$(cat "$xkeen_config")
_run_user_hook post_start
[ -s "$work/skipped" ]
[ "$(id -u)" = 0 ] || { echo "SKIP root-owned hooks"; exit 0; }
_run_user_hook on_failure core_exit
# Test only the event dispatch. Never change host firewall or real locks.
eval "$(awk '/^emergency_clear\(\) \{/,/^}/' "$src")"
_acquire_proxy_mutex() { :; }
_release_proxy_mutex() { :; }
_release_coldstart_guard() { :; }
cleanup_fd_monitor() { :; }
clean_firewall() { :; }
enable_killswitch() { [ "$result" = ok ]; }
xkeen_rundir=$work
keep_killswitch=off
policy_mark=1
policy_mark_full=''
user_policies=''
killswitch=on
result=ok
emergency_clear
result=fail
emergency_clear || :
sleep 1
grep -qx 'on_failure:on_failure:core_exit:mihomo:Hybrid' "$work/event.log"
grep -qx 'on_killswitch:on_killswitch:emergency:mihomo:Hybrid' "$work/event.log"
[ "$(wc -l < "$work/event.log")" -eq 2 ]
echo 'OK hooks'
