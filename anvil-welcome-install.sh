#!/bin/bash
# Installs the Anvil OS welcome screen. Run: su -c "bash anvil-welcome-install.sh"
set -e
export DEBIAN_FRONTEND=noninteractive
[ "$(id -u)" -eq 0 ] || { echo "Please run as root."; exit 1; }
apt update
apt install -y zenity flatpak

cat > /usr/local/bin/anvil-welcome <<'APP'
#!/bin/bash
done_file="$HOME/.config/anvil-welcome-done"
[ -f "$done_file" ] && [ "$1" != "--again" ] && exit 0
# Do not run inside the live ISO session; it only runs on an installed system
if [ "$1" != "--again" ] && grep -qw 'boot=live' /proc/cmdline; then exit 0; fi

zenity --info --width=360 --title="Welcome" \
  --text="Welcome to Anvil OS!\n\nLet’s set up your apps." || exit 0

apps=$(zenity --list --checklist --width=420 --height=300 --title="Choose apps" \
  --text="You need an internet connection." \
  --column="Install" --column="ID" --column="App" \
  --hide-column=2 --print-column=2 --separator=" " \
  TRUE com.valvesoftware.Steam "Steam" \
  TRUE org.vinegarhq.Sober "Roblox (Sober, unofficial)" \
  TRUE com.discordapp.Discord "Discord") || exit 0

if [ -n "$apps" ]; then
  log="$HOME/anvil-welcome.log"
  status_file=$(mktemp)
  # shellcheck disable=SC2086  # $apps is a space-separated list of app IDs
  (
    flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo &&
    flatpak install --user --noninteractive -y flathub $apps
    echo $? > "$status_file"
  ) 2>&1 | tee "$log" | zenity --progress --pulsate --auto-close --no-cancel \
    --title="Installing" --text="Downloading your apps. This can take a while."
  status=$(cat "$status_file"); rm -f "$status_file"
  if [ "${status:-1}" != 0 ]; then
    zenity --error --text="Some apps did not install. See anvil-welcome.log in your home folder."
    exit 1
  fi
fi

mkdir -p "$HOME/.config" && touch "$done_file"
zenity --info --text="All set. Log out and back in to see new apps in the menu."
APP
chmod 755 /usr/local/bin/anvil-welcome

cat > /etc/xdg/autostart/anvil-welcome.desktop <<'D'
[Desktop Entry]
Type=Application
Name=Anvil Welcome
Exec=/usr/local/bin/anvil-welcome
Terminal=false
OnlyShowIn=XFCE;
D
echo "Installed. It opens at the next login."
