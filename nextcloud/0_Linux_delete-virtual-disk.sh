#!/usr/bin/env bash
set -euo pipefail

IMG_PATH="${1:-$PWD/nextcloud.img}"
MOUNT_DIR="${2:-$PWD/nextcloud-disk}"

if mountpoint -q "$MOUNT_DIR" 2>/dev/null; then
  sudo umount "$MOUNT_DIR"
fi

# Detach any leftover loop device pointing to this image
for loop_dev in $(losetup -j "$IMG_PATH" | cut -d: -f1); do
  sudo losetup -d "$loop_dev"
done

if grep -Fq "$IMG_PATH" /etc/fstab; then
  sudo cp /etc/fstab "/etc/fstab.bak.$(date +%F-%H%M%S)"
  sudo sed -i "\|$IMG_PATH|d" /etc/fstab
  sudo systemctl daemon-reload
fi

rm -f "$IMG_PATH"
if [[ -d "$MOUNT_DIR" ]]; then
  sudo rmdir "$MOUNT_DIR" 2>/dev/null || echo "Note: $MOUNT_DIR is not empty; inspect before removing."
fi

echo "Cleaned up $IMG_PATH and $MOUNT_DIR"