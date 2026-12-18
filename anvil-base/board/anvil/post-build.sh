#!/bin/sh
# Runs after Buildroot has assembled the root filesystem. $1 is the target dir.
# Replaces the Buildroot identity with Anvil's.
set -e
TARGET_DIR="$1"
cat > "$TARGET_DIR/usr/lib/os-release" <<OSR
NAME="Anvil OS"
PRETTY_NAME="Anvil OS"
ID=anvil
VERSION_ID=0.1
VERSION="0.1 (stage 1)"
HOME_URL="https://github.com/heapr/anvil-os"
OSR
ln -sf ../usr/lib/os-release "$TARGET_DIR/etc/os-release"

# Turn on the desktop services (Buildroot does not enable services that packages install)
WANTS="$TARGET_DIR/usr/lib/systemd/system/multi-user.target.wants"
mkdir -p "$WANTS"
ln -sf ../seatd.service "$WANTS/seatd.service"
ln -sf ../anvil-session.service "$WANTS/anvil-session.service"
