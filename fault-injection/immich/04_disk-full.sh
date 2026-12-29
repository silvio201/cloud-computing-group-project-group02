#!/usr/bin/env bash
# Fault: the Immich disk is filled to about 93 %. A restart can NOT solve this.
# Expected: ImmichDiskFastVoll fires and a mail arrives in Mailpit.
source "$(dirname "$0")/common.sh"
require_root
# Without this check the file would end up on the system disk
mountpoint -q "$DISK" || die "$DISK is not mounted"
[[ ! -e $FILL_FILE ]] || die "$FILL_FILE already exists, run ./reset.sh"

read -r size avail < <(df -B1 --output=size,avail "$DISK" | tail -1)
bytes=$((avail - size * 7 / 100))
(( bytes > 0 )) || die "disk is already more than 93 % full"
fallocate -l "$bytes" "$FILL_FILE"
df -h "$DISK"
log "Disk filled. Remove the file with ./reset.sh"
