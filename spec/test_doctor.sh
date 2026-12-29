#!/bin/sh
set -eu
root=${ROOT:-/repo}
. "$root/scripts/_xkeen/04_tools/03_tools_diagnostic.sh"
curl_api() { echo '[{"description":"XKEEN"},{"description":"Vpn"},{"description":"FULL"},{"description":"extra"},{"description":"xkeen_full"}]'; }
_xkeen_json_clean='{"xkeen":{"policy_name":" VPN ","policy_full_name":"full","policy":[{"name":"Extra"}]}}'
[ "$(diagnostic_policies | jq -r 'map(.description)|join(",")')" = Vpn,FULL,extra ]
_xkeen_json_clean='{"xkeen":{"policy_name":"vpn","policy_full_name":"VPN"}}'
[ "$(diagnostic_policies | jq -r 'map(.description)|join(",")')" = XKEEN,xkeen_full ]
_xkeen_json_clean='{bad'
if diagnostic_policies; then exit 1; fi
_xkeen_json_clean='{}'
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
file_netfilter_hook=$work/proxy.sh
cat > "$file_netfilter_hook" <<'HOOK'
name_client='xray'
mode_proxy='Hybrid'
name_chain='xkeen'
port_redirect='5000'
port_tproxy='5001'
network_tproxy='udp'
iptables_supported='true'
ip6tables_supported='false'
exit 99
HOOK
chmod 700 "$file_netfilter_hook"
diagnostic_process_snapshot() { name_client=xray; diagnostic_pid=123; }
_doctor_listener() { [ "$1:$2" = tcp:5000 ] || [ "$1:$2" = udp:5001 ]; }
iptables() { echo "-A PREROUTING -p tcp -j ${target:-xkeen}"; }
doctor
target=xkeen_old
if doctor >/dev/null; then exit 1; fi
target=xkeen
_doctor_listener() { return 1; }
if doctor >/dev/null; then exit 1; fi
diagnostic_process_snapshot() { return 1; }
if doctor >/dev/null; then exit 1; fi
echo 'OK doctor'
