#!/usr/bin/env bash
# Fault: the Immich server is stopped. A restart solves it.
# Expected: ImmichDown fires, the Remediation Controller restarts the container.
source "$(dirname "$0")/common.sh"
require_root
require_healthy

log "Stopping $CONTAINER"
docker stop "$CONTAINER" >/dev/null
log "Waiting for recovery (the measured time is the MTTR)"
wait_for_recovery "${TIMEOUT:-600}" || die "not recovered, run ./reset.sh"
