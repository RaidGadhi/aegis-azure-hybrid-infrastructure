#!/usr/bin/env bash
set -euo pipefail
[[ $# == 1 && $EUID == 0 ]] || { echo "Usage: sudo $0 BACKUP_DIRECTORY"; exit 2; }
[[ $(hostname -s) =~ ^aegis-node[12]$ ]] || exit 2
start=$(date +%s%N)
expected=$(awk 'NR==1 {print $1}' "$1/SHA256SUMS")
[[ $expected =~ ^[[:xdigit:]]{64}$ ]]
actual=$(sha256sum "$1/record.json" | cut -d' ' -f1)
[[ $expected == "$actual" ]] || { echo 'Checksum mismatch; refusing restore'; exit 1; }
python3 -m json.tool "$1/record.json" >/dev/null
tmp=$(mktemp /srv/aegis/.restore.XXXXXX); trap 'rm -f "$tmp"' EXIT
install -m 0644 "$1/record.json" "$tmp"
mv -f "$tmp" /srv/aegis/record.json
[[ $(sha256sum /srv/aegis/record.json | cut -d' ' -f1) == "$expected" ]]
served=$(curl -fsS http://127.0.0.1:8080/record.json | sha256sum | cut -d' ' -f1)
[[ $served == "$expected" ]] || { echo "HTTP checksum mismatch"; exit 1; }
printf 'Verified HTTP SHA256=%s\n' "$served"
printf 'Restore operation elapsed_ms=%s backup_utc=%s\n' "$(( ($(date +%s%N)-start)/1000000 ))" "$(cat "$1/backup-utc.txt")"
