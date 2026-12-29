#!/usr/bin/env bash
set -euo pipefail

NEXTCLOUD_URL="http://localhost:8080"
NC_USER="admin"
NC_PASS="nextcloud"   # Prefer a Nextcloud App Password over main login

LOCAL_FILE="${1:?Usage: $0 <local-file> [remote-prefix] [iterations]}"
REMOTE_PREFIX="${2:-loadtest}"
ITERATIONS="${3:-0}"

REMOTE_PREFIX="${REMOTE_PREFIX#/}"
REMOTE_PREFIX="${REMOTE_PREFIX%/}"
EXT="${LOCAL_FILE##*.}"
BASE_NAME="$(basename "$LOCAL_FILE")"
if [[ "$EXT" == "$BASE_NAME" ]]; then
  EXT=""
else
  EXT=".${EXT}"
fi

#Creates loadtest on first execution
curl -i -u "admin:nextcloud" -X MKCOL \
  "http://localhost:8080/remote.php/dav/files/admin/loadtest"

i=1
while [[ "$ITERATIONS" -eq 0 || "$i" -le "$ITERATIONS" ]]; do
  TS="$(date +%s)"
  REMOTE_NAME="upload_${i}_${TS}${EXT}"
  REMOTE_PATH="${REMOTE_PREFIX:+${REMOTE_PREFIX}/}${REMOTE_NAME}"
  TARGET_URL="${NEXTCLOUD_URL%/}/remote.php/dav/files/${NC_USER}/${REMOTE_PATH}"

  HTTP_CODE=$(curl -sS -o /dev/null -w "%{http_code}" \
    -u "${NC_USER}:${NC_PASS}" \
    -T "$LOCAL_FILE" \
    "$TARGET_URL" || echo "000")

  echo "[$(date +%H:%M:%S)] #$i -> HTTP $HTTP_CODE ($REMOTE_PATH)"

  i=$((i + 1))
  sleep 1
done
