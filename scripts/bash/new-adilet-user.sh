#!/usr/bin/env bash
# new-adilet-user.sh - onboard an Adilet Law Partners employee on srv-adilet01
set -euo pipefail

readonly SHARE_ROOT="/srv/share"
readonly STAFF_GROUP="adilet-staff"
readonly LOG_FILE="/var/log/adilet-onboarding.log"

log() {
    local line
    line="$(date '+%F %T') [$1] $2"
    echo "$line"
    echo "$line" >> "$LOG_FILE"
}
die() { log ERROR "$1"; exit 1; }

if [[ $# -ne 2 ]]; then
    echo "Usage: sudo $0 <username> <lawyers|assistants|management>" >&2
    exit 2
fi
if [[ $EUID -ne 0 ]]; then
    echo "Run as root (sudo)." >&2
    exit 1
fi

user="$1"
dept="$2"

[[ "$user" =~ ^[a-z][a-z0-9]{1,19}$ ]] || die "bad username '$user'"
case "$dept" in
    lawyers | assistants | management) ;;
    *) die "unknown department '$dept'" ;;
esac
[[ -d "$SHARE_ROOT" ]] || die "$SHARE_ROOT does not exist"

dept_group="adilet-$dept"
log INFO "onboarding '$user' into '$dept' (run by ${SUDO_USER:-root})"

for g in "$STAFF_GROUP" "$dept_group"; do
    if getent group "$g" > /dev/null; then
        log INFO "group $g exists"
    else
        groupadd "$g"
        log INFO "created group $g"
    fi
done

if id "$user" &> /dev/null; then
    log INFO "user $user exists - not recreated"
else
    useradd --no-create-home --shell /usr/sbin/nologin --comment "Adilet Law $dept" "$user"
    log INFO "created user $user"
fi

for g in "$STAFF_GROUP" "$dept_group"; do
    if [[ " $(id -nG "$user") " == *" $g "* ]]; then
        log INFO "$user already in $g"
    else
        usermod -aG "$g" "$user"
        log INFO "added $user to $g"
    fi
done

install -d -o root -g "$STAFF_GROUP" -m 0750 "$SHARE_ROOT/users"
install -d -o root -g "$dept_group" -m 2770 "$SHARE_ROOT/$dept"
install -d -o "$user" -g "$STAFF_GROUP" -m 0700 "$SHARE_ROOT/users/$user"
log INFO "folders ok: $SHARE_ROOT/$dept (2770) and $SHARE_ROOT/users/$user (0700)"

if command -v pdbedit > /dev/null \
    && pdbedit -L 2> /dev/null | awk -F: -v u="$user" '$1 == u {f = 1} END {exit !f}'; then
    log INFO "samba account for $user exists"
else
    log WARN "next step: sudo smbpasswd -a $user"
fi

log INFO "done: $user"
