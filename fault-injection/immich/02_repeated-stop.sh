#!/usr/bin/env bash
# Fault: the Immich server is stopped again after every recovery.
# Expected: after its maximum number of retries the controller gives up and escalates.
source "$(dirname "$0")/common.sh"
require_root
require_healthy

ROUNDS="${ROUNDS:-5}"
for ((i = 1; i <= ROUNDS; i++)); do
  log "Round $i/$ROUNDS: stopping $CONTAINER"
  docker stop "$CONTAINER" >/dev/null
  if ! wait_for_recovery "${TIMEOUT:-420}"; then
    log "No recovery in round $i: the controller has stopped restarting (or is not running)"
    log "Check Mailpit for the escalation, then run ./reset.sh"
    exit 0
  fi
done
log "All $ROUNDS rounds were recovered: the guardrail did NOT stop the restarts"
exit 1
