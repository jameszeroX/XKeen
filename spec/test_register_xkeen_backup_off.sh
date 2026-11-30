#!/bin/sh

root=/repo
pass=0
fail=0
work=$(mktemp -d) || exit 1
trap 'rm -rf "$work"' EXIT INT TERM

check() {
    if [ "$2" = "$3" ]; then
        printf 'OK   %s\n' "$1"
        pass=$((pass + 1))
    else
        printf 'FAIL %s: expected [%s], got [%s]\n' "$1" "$3" "$2"
        fail=$((fail + 1))
    fi
}

. "$root/scripts/_xkeen/02_install/07_install_register/02_register_xkeen.sh"
. "$root/scripts/_xkeen/04_tools/05_tools_choice/02_choice_xkeen.sh"
warn_calls=0
backups_dir_warn() { warn_calls=$((warn_calls + 1)); }

setup() {
    case_dir="$work/$1"
    initd_dir="$case_dir/init.d"
    backups_dir="$case_dir/backups"
    xinstall_dir="$case_dir/install"
    initd_file="$initd_dir/S05xkeen"
    old_initd_file="$initd_dir/S24xray"
    pre_initd_file="$initd_dir/S99xkeen"
    old_start_file="$initd_dir/S99xkeenstart"
    script_file="$xinstall_dir/07_install_register/04_register_init.sh"
    mkdir -p "$initd_dir" "$(dirname "$script_file")" || exit 1
    cat > "$script_file" <<'X'
#!/bin/sh
name_client="xray"
start_auto="off"
start_delay="1"
backup="on"
X
    warn_calls=0
}

# backup=off: the directory must not appear, values must still be migrated
setup off
cat > "$initd_file" <<'X'
#!/bin/sh
name_client="mihomo"
start_auto="on"
start_delay="13"
backup="off"
X
(register_xkeen_initd) >/dev/null 2>&1
rc=$?
check 'backup=off registration succeeds' "$rc" 0
check 'backup=off does not create backups directory' "$([ -e "$backups_dir" ] && echo yes || echo no)" no
check 'backup=off migrates proxy choice' "$(grep -c '^name_client="mihomo"$' "$initd_file")" 1
check 'backup=off migrates autostart' "$(grep -c '^start_auto="on"$' "$initd_file")" 1
check 'backup=off migrates start delay' "$(grep -c '^start_delay="13"$' "$initd_file")" 1
check 'backup=off keeps backup=off in new init script' "$(grep -c '^backup="off"$' "$initd_file")" 1
check 'backup=off leaves no temporary files' "$(ls "$initd_dir" | wc -l | tr -d ' ')" 1
check 'backup=off init script stays executable' "$([ -x "$initd_file" ] && echo yes || echo no)" yes

# backup=off with legacy files: nothing is copied, legacy files are removed
setup off_legacy
printf 'name_client="mihomo"\nbackup="off"\n' > "$old_initd_file"
printf 'autostart=on\nstart_delay=23\n' > "$old_start_file"
(register_xkeen_initd) >/dev/null 2>&1
check 'backup=off legacy: no backups directory' "$([ -e "$backups_dir" ] && echo yes || echo no)" no
check 'backup=off legacy: values migrated from S24xray and S99xkeenstart' "$(grep -c -e '^name_client="mihomo"$' -e '^start_auto=on$' -e '^start_delay=23$' "$initd_file")" 3
check 'backup=off legacy: legacy files removed' "$(ls "$initd_dir")" S05xkeen

# backup=on: the copy is kept and the warning hook is called from the main shell
setup on
cat > "$initd_file" <<'X'
#!/bin/sh
name_client="mihomo"
start_auto="on"
start_delay="13"
backup="on"
X
current_datetime='2099-03-03_00-00-00'
date() { printf '%s\n' "$current_datetime"; }
(register_xkeen_initd) >/dev/null 2>&1
check 'backup=on keeps the previous init script' "$(grep -c '^name_client="mihomo"$' "$backups_dir/${current_datetime}_S05xkeen")" 1
check 'backup=on migrates values' "$(grep -c '^start_delay="13"$' "$initd_file")" 1
register_xkeen_initd >/dev/null 2>&1
check 'backup=on calls warning hook in the main shell' "$warn_calls" 1

# backup=on without the parameter (old init script): backup is kept, legacy files removed
setup legacy_on
printf 'name_client="mihomo"\n' > "$pre_initd_file"
(register_xkeen_initd) >/dev/null 2>&1
check 'missing backup parameter defaults to a backup copy' "$(ls "$backups_dir" 2>/dev/null | wc -l | tr -d ' ')" 1
check 'missing backup parameter: legacy file removed' "$(ls "$initd_dir")" S05xkeen

# choice_backup_xkeen with an explicit file argument
printf 'backup=" OFF "\n' > "$work/probe"
choice_backup_xkeen "$work/probe"; check 'choice_backup_xkeen reads the given file' "$?" 0
printf 'backup="on"\n' > "$work/probe"
choice_backup_xkeen "$work/probe"; check 'choice_backup_xkeen on is not off' "$?" 1
choice_backup_xkeen "$work/missing"; check 'choice_backup_xkeen missing file is not off' "$?" 1

printf '\n=== passed: %s, failed: %s ===\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
