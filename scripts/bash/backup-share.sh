#!/usr/bin/env bash
# backup-share.sh - nightly backup of Adilet Law Partners share on srv-adilet01
set -euo pipefail

SRC="${SRC:-/srv/share}"
DEST="${DEST:-/srv/backup}"
KEEP="${KEEP:-7}"
LOG_FILE="${LOG_FILE:-/var/log/adilet-backup.log}"
LOCK_FILE="${LOCK_FILE:-/run/adilet-backup.lock}"

log() {
    local line
    line="$(date '+%F %T') [$1] $2"
    echo "$line"
    echo "$line" >> "$LOG_FILE"
}
fail() { log ERROR "$1"; exit 1; }

exec 9> "$LOCK_FILE"
flock -n 9 || fail "another backup is still running"

[[ -d "$SRC" ]] || fail "source $SRC not found"
[[ -d "$DEST" ]] || fail "destination $DEST not found"

need=$(du -sb "$SRC" | cut -f1)
avail=$(df --output=avail -B1 "$DEST" | tail -n 1 | tr -d ' ')
((avail > need)) || fail "not enough space on $DEST: need $need bytes, have $avail"

stamp="$(date '+%Y-%m-%d_%H%M')"
archive="$DEST/share-$stamp.tar.gz"
tmp="$archive.part"
trap 'rm -f "$tmp"' EXIT

log INFO "start: $SRC -> $archive"
rc=0
tar --create --gzip --file "$tmp" --directory "$(dirname "$SRC")" "$(basename "$SRC")" || rc=$?
if ((rc > 1)); then
    fail "tar failed with exit code $rc"
elif ((rc == 1)); then
    log WARN "some files changed during backup; archive kept"
fi

tar --list --gzip --file "$tmp" > /dev/null || fail "archive test failed"
mv "$tmp" "$archive"
chmod 600 "$archive"
log INFO "archive ok: $(basename "$archive") ($(du -h "$archive" | cut -f1))"

mapfile -t archives < <(find "$DEST" -maxdepth 1 -type f -name 'share-*.tar.gz' | sort)
excess=$((${#archives[@]} - KEEP))
for ((i = 0; i < excess; i++)); do
    rm -f -- "${archives[i]}"
    log INFO "rotated out $(basename "${archives[i]}")"
done

log INFO "done: $(find "$DEST" -maxdepth 1 -type f -name 'share-*.tar.gz' | wc -l) archives kept"
