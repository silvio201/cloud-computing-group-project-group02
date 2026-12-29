#!/usr/bin/env bash
set -euo pipefail

SIZE="${1:-2G}"
IMG_PATH="${2:-$PWD/nextcloud.img}"
MOUNT_DIR="${3:-$PWD/nextcloud-disk}"
OWNER_UID_GID="${4:-33:33}"
ADD_FSTAB="${ADD_FSTAB:-0}"

if mountpoint -q "$MOUNT_DIR" 2>/dev/null; then
  echo "Error: $MOUNT_DIR is already mounted." >&2
  exit 1
fi

mkdir -p "$(dirname "$IMG_PATH")" "$MOUNT_DIR"

# Create a sparse/allocated virtual disk file
fallocate -l "$SIZE" "$IMG_PATH"

# Format as ext4
mkfs.ext4 -F "$IMG_PATH"

# Mount via loop device
sudo mount -o loop "$IMG_PATH" "$MOUNT_DIR"

# Set ownership for container user (e.g., Nextcloud www-data 33:33)
sudo chown -R "$OWNER_UID_GID" "$MOUNT_DIR"

if [[ "$ADD_FSTAB" == "1" ]]; then
  FSTAB_LINE="$IMG_PATH  $MOUNT_DIR  ext4  loop,defaults,nofail  0  0"
  if ! grep -Fq "$IMG_PATH" /etc/fstab; then
    sudo cp /etc/fstab "/etc/fstab.bak.$(date +%F-%H%M%S)"
    echo "$FSTAB_LINE" | sudo tee -a /etc/fstab >/dev/null
    sudo systemctl daemon-reload
  fi
fi

echo "Created and mounted $IMG_PATH ($SIZE) at $MOUNT_DIR"
