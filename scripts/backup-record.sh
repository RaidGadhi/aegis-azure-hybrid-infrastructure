#!/usr/bin/env bash
set -euo pipefail
[[ $# == 1 ]] || { echo "Usage: $0 NEW_BACKUP_DIRECTORY"; exit 2; }
mkdir -m 700 "$1"
cp /srv/aegis/record.json "$1/record.json"
(cd "$1"; sha256sum record.json > SHA256SUMS; date -u +%FT%TZ > backup-utc.txt)
echo "Backup captured: $(cat "$1/backup-utc.txt")"
