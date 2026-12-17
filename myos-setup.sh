#!/bin/bash
# MyOS setup, stage 1. Run on a fresh Debian 13 install:
#   su -c "bash myos-setup.sh"
set -e
export DEBIAN_FRONTEND=noninteractive

if [ "$(id -u)" -ne 0 ]; then
  echo "Please run as root: su -c \"bash $0\""
  exit 1
fi

apt update
apt install -y flatpak curl git

flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

# Apps: Steam, Roblox (Sober) and Discord
failed=""
for app in com.valvesoftware.Steam org.vinegarhq.Sober com.discordapp.Discord; do
  flatpak install --noninteractive -y flathub "$app" || { echo "FAILED: $app"; failed="$failed $app"; }
done

if [ -n "$failed" ]; then
  echo "Some apps did not install:$failed"
  exit 1
fi
echo "Done. Restart the computer to see the new apps in the menu."
