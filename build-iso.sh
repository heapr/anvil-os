#!/bin/bash
# Keep the anvil-*.sh files beside this one.
# Usage: sudo bash build-iso.sh https://github.com/YOU/anvil-os.git
# Needs a Debian 13 (trixie) system; the GitHub workflow runs it in a trixie container.
set -e
export DEBIAN_FRONTEND=noninteractive
[ "$(id -u)" -eq 0 ] && [ -n "$1" ] || { echo "Usage: sudo bash $0 REPO_URL"; exit 1; }
SRC=$(cd "$(dirname "$0")" && pwd)
apt-get update
apt-get install -y live-build debootstrap xorriso squashfs-tools mtools dosfstools ca-certificates
rm -rf /root/anvil-build; mkdir -p /root/anvil-build; cd /root/anvil-build
lb config --distribution trixie --architectures amd64 --debian-installer live \
  --archive-areas "main contrib non-free-firmware" \
  --iso-volume ANVIL --iso-application "Anvil OS" \
  --bootappend-live "boot=live components quiet splash"
mkdir -p config/package-lists config/hooks/normal
echo "task-xfce-desktop flatpak git curl sudo network-manager-gnome firefox-esr" > config/package-lists/anvil.list.chroot
D=config/includes.chroot/usr/local/share/anvil; mkdir -p $D
cp "$SRC"/anvil-theme.sh "$SRC"/anvil-welcome-install.sh "$SRC"/anvil-updater-install.sh $D/
cat > config/hooks/normal/0100-anvil.hook.chroot <<H
#!/bin/sh
set -e
export DEBIAN_FRONTEND=noninteractive
cd /usr/local/share/anvil
ANVIL_ISO=1 bash anvil-theme.sh
bash anvil-welcome-install.sh
bash anvil-updater-install.sh "$1"
H
chmod +x config/hooks/normal/0100-anvil.hook.chroot
lb build
cp ./*.iso "$SRC"/anvil-os.iso
echo "Built $SRC/anvil-os.iso"
