#!/usr/bin/env bash
# Reverts all faults of the scripts in this folder.
source "$(dirname "$0")/common.sh"
require_root
mountpoint -q "$DISK" || die "$DISK is not mounted, mount it first"

rm -f "$FILL_FILE"
while IFS= read -r f; do
  mv -f "$f" "${f%.fault}"
done < <(find "$DATA" -mindepth 2 -maxdepth 2 -name .immich.fault)

log "Restarting $CONTAINER"
docker restart "$CONTAINER" >/dev/null
wait_for_recovery "${TIMEOUT:-180}" || die "still down, check: docker logs $CONTAINER"
