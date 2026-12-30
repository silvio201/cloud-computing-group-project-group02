#!/usr/bin/env bash
# Shared settings and helpers for the Immich fault injection scripts.
set -euo pipefail

CONTAINER="${IMMICH_CONTAINER:-immich_server}"
URL="${IMMICH_URL:-http://localhost:2283/api/server/ping}"
DISK="${IMMICH_DISK:-/mnt/immich-disk}"
DATA="${IMMICH_DATA:-$DISK/immich}"
FILL_FILE="$DISK/fault-fill.bin"

log() { echo "[$(date '+%H:%M:%S')] $*"; }
die() { echo "Error: $*" >&2; exit 1; }

require_root() { [[ $EUID -eq 0 ]] || die "please run with sudo"; }

is_up() { curl -fs --max-time 3 "$URL" >/dev/null 2>&1; }

require_healthy() { is_up || die "Immich does not answer on $URL. Run ./reset.sh first."; }

# wait_for_recovery <timeout in seconds> ; prints the time since the call
wait_for_recovery() {
  local start=$SECONDS
  while ! is_up; do
    (( SECONDS - start < $1 )) || return 1
    sleep 2
  done
  log "Immich answers again after $((SECONDS - start)) s"
}
