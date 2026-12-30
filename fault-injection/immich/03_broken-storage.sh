#!/usr/bin/env bash
# Fault: Immich's storage marker files (.immich) are missing. Immich checks them
# on startup and refuses to start, so a restart can NOT solve this.
# Expected: restarts fail, the alert comes back, a human has to step in.
source "$(dirname "$0")/common.sh"
require_root
require_healthy

mapfile -t markers < <(find "$DATA" -mindepth 2 -maxdepth 2 -name .immich)
(( ${#markers[@]} > 0 )) || die "no .immich files found below $DATA"

for f in "${markers[@]}"; do
  mv "$f" "$f.fault"
done
log "Hid ${#markers[@]} marker files"
log "Stopping $CONTAINER"
docker stop "$CONTAINER" >/dev/null

log "Watching whether a restart helps"
if wait_for_recovery "${TIMEOUT:-300}"; then
  log "Immich recovered although the storage is broken: fault injection failed"
  exit 1
fi
log "Still down, as expected. Fix it with ./reset.sh"
