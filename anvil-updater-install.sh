#!/bin/bash
# Usage: sudo bash anvil-updater-install.sh https://github.com/YOU/anvil-os.git
set -e
export DEBIAN_FRONTEND=noninteractive
[ "$(id -u)" -eq 0 ] && [ -n "$1" ] || { echo "Usage: sudo bash $0 REPO_URL"; exit 1; }
apt-get update; apt-get install -y git unattended-upgrades
mkdir -p /etc/anvil /var/lib/anvil/done
echo "$1" > /etc/anvil/repo
cat > /usr/local/sbin/anvil-update <<'U'
#!/bin/bash
# Pulls the repo and runs each new script in updates/ once, in name order.
# Stops at the first failure so later updates never run out of order; the
# failed one is retried on the next run.
set -e
R=/var/lib/anvil/repo
if [ -d "$R/.git" ]; then
  # reset instead of "pull --ff-only" so a force-pushed repo cannot wedge updates
  git -C "$R" fetch --quiet origin HEAD
  git -C "$R" reset --hard --quiet FETCH_HEAD
else
  git clone "$(cat /etc/anvil/repo)" "$R"
fi
mkdir -p /var/lib/anvil/done
for f in "$R"/updates/*.sh; do
  [ -f "$f" ] || continue
  m=/var/lib/anvil/done/$(basename "$f")
  [ -f "$m" ] && continue
  if bash "$f"; then
    touch "$m"
  else
    echo "anvil-update: $f failed, stopping" >&2
    exit 1
  fi
done
# keep system-wide Flatpak apps current too (a failure here must not fail the update)
flatpak update --noninteractive -y || true
U
chmod 755 /usr/local/sbin/anvil-update
cat > /etc/systemd/system/anvil-update.service <<'S'
[Unit]
Description=Anvil OS update
Wants=network-online.target
After=network-online.target
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/anvil-update
S
cat > /etc/systemd/system/anvil-update.timer <<'T'
[Unit]
Description=Check for Anvil OS updates
[Timer]
OnBootSec=3min
OnUnitActiveSec=6h
[Install]
WantedBy=timers.target
T
printf 'APT::Periodic::Update-Package-Lists "1";\nAPT::Periodic::Unattended-Upgrade "1";\n' > /etc/apt/apt.conf.d/20auto-upgrades
systemctl enable anvil-update.timer
echo "Updater installed. Restart to start it."
