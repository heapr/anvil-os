#!/bin/bash
# Anvil OS theme for Debian 13 + Xfce. Run: su -c "bash anvil-theme.sh"
set -e
export DEBIAN_FRONTEND=noninteractive
[ "$(id -u)" -eq 0 ] || { echo 'Run as root: su -c "bash anvil-theme.sh"'; exit 1; }
if [ -n "$ANVIL_ISO" ]; then H=/etc/skel; else U=$(id -nu 1000); H=$(getent passwd "$U" | cut -d: -f6); fi

apt update
apt install -y xfce4-whiskermenu-plugin xfce4-pulseaudio-plugin papirus-icon-theme \
  gnome-themes-extra fonts-inter librsvg2-bin plymouth plymouth-themes \
  x11-xserver-utils xfconf lightdm-gtk-greeter

# Wallpaper
mkdir -p /usr/share/backgrounds
cat > /tmp/wall.svg <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1456 819">
<rect width="1456" height="819" fill="#0d2441"/>
<g transform="rotate(28 1100 420)">
<rect x="575" y="0" width="1100" height="640" rx="130" fill="#143f6a"/>
<rect x="835" y="100" width="900" height="600" rx="110" fill="#1b5f86"/>
<rect x="1070" y="280" width="600" height="500" rx="70" fill="#268896"/>
</g></svg>
SVG
rsvg-convert /tmp/wall.svg -o /usr/share/backgrounds/anvil.png

# Sign-in screen
mkdir -p /etc/lightdm/lightdm-gtk-greeter.conf.d
cat > /etc/lightdm/lightdm-gtk-greeter.conf.d/50-anvil.conf <<'CONF'
[greeter]
background=/usr/share/backgrounds/anvil.png
theme-name=Adwaita-dark
icon-theme-name=Papirus-Dark
font-name=Inter 11
position=50%,center 50%,center
CONF

# Boot screen
T=/usr/share/plymouth/themes/anvil; mkdir -p $T
cat > /tmp/logo.svg <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" width="300" height="190">
<g fill="#5aaeff"><rect x="109" y="0" width="38" height="38" rx="7"/><rect x="153" y="0" width="38" height="38" rx="7"/>
<rect x="109" y="44" width="38" height="38" rx="7"/><rect x="153" y="44" width="38" height="38" rx="7"/></g>
<text x="154" y="155" font-family="Inter" font-size="32" font-weight="600" letter-spacing="8" text-anchor="middle" fill="#eef2f8">ANVIL</text></svg>
SVG
echo '<svg xmlns="http://www.w3.org/2000/svg" width="44" height="44" fill="none" stroke-width="4"><circle cx="22" cy="22" r="19" stroke="#2a3446"/><path d="M41 22A19 19 0 0 1 22 41" stroke="#5aaeff"/></svg>' > /tmp/spin.svg
rsvg-convert /tmp/logo.svg -o $T/logo.png
rsvg-convert /tmp/spin.svg -o $T/spin.png
cat > $T/anvil.plymouth <<CONF
[Plymouth Theme]
Name=Anvil
ModuleName=script
[script]
ImageDir=$T
ScriptFile=$T/anvil.script
CONF
cat > $T/anvil.script <<'PLY'
Window.SetBackgroundTopColor(0.04, 0.05, 0.08);
Window.SetBackgroundBottomColor(0.04, 0.05, 0.08);
logo = Sprite(Image("logo.png"));
logo.SetX(Window.GetWidth()/2 - 150); logo.SetY(Window.GetHeight()/2 - 130);
img = Image("spin.png"); spin = Sprite(img); a = 0;
spin.SetX(Window.GetWidth()/2 - 22); spin.SetY(Window.GetHeight()/2 + 90);
fun refresh() { a += 0.1; spin.SetImage(img.Rotate(a)); }
Plymouth.SetRefreshFunction(refresh);
PLY
mkdir -p /etc/default/grub.d; echo 'GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"' > /etc/default/grub.d/anvil.cfg
[ -n "$ANVIL_ISO" ] || update-grub
if [ -n "$ANVIL_ISO" ]; then
  # live-build built the initramfs before this hook ran, so rebuild it to include the theme
  plymouth-set-default-theme anvil
  update-initramfs -u -k all
else
  plymouth-set-default-theme -R anvil
fi

# Taskbar and dark look
C=$H/.config/xfce4; X=$C/xfconf/xfce-perchannel-xml
mkdir -p "$X" "$H/.config/autostart"

n=2
for app in /usr/share/applications/thunar.desktop /usr/share/applications/firefox-esr.desktop \
  /usr/share/applications/xfce4-terminal.desktop; do
  mkdir -p "$C/panel/launcher-$n"
  if [ -f "$app" ]; then cp "$app" "$C/panel/launcher-$n/app.desktop"; fi
  n=$((n+1))
done
# "flatpak run" finds Steam whether it was installed system-wide or per-user by the welcome screen
mkdir -p "$C/panel/launcher-5"
cat > "$C/panel/launcher-5/app.desktop" <<'STEAM'
[Desktop Entry]
Type=Application
Name=Steam
Exec=flatpak run com.valvesoftware.Steam
Icon=com.valvesoftware.Steam
Categories=Game;
STEAM

{
echo '<?xml version="1.0" encoding="UTF-8"?><channel name="xfce4-panel" version="1.0">'
echo '<property name="configver" type="int" value="2"/>'
echo '<property name="panels" type="array"><value type="int" value="1"/>'
echo '<property name="dark-mode" type="bool" value="true"/><property name="panel-1" type="empty">'
echo '<property name="position" type="string" value="p=8;x=0;y=0"/><property name="length" type="double" value="100"/>'
echo '<property name="position-locked" type="bool" value="true"/><property name="size" type="uint" value="48"/>'
echo '<property name="plugin-ids" type="array">'
for i in 1 2 3 4 5 6 7 8 9 10; do echo "<value type=\"int\" value=\"$i\"/>"; done
echo '</property></property></property><property name="plugins" type="empty">'
p() { echo "<property name=\"plugin-$1\" type=\"string\" value=\"$2\"/>"; }
p 1 whiskermenu
for i in 2 3 4 5; do
  echo "<property name=\"plugin-$i\" type=\"string\" value=\"launcher\"><property name=\"items\" type=\"array\"><value type=\"string\" value=\"app.desktop\"/></property></property>"
done
p 6 tasklist
echo '<property name="plugin-7" type="string" value="separator"><property name="expand" type="bool" value="true"/><property name="style" type="uint" value="0"/></property>'
p 8 systray; p 9 pulseaudio; p 10 clock
echo '</property></channel>'
} > "$X/xfce4-panel.xml"

cat > "$X/xsettings.xml" <<'XML'
<?xml version="1.0" encoding="UTF-8"?><channel name="xsettings" version="1.0">
<property name="Net" type="empty"><property name="ThemeName" type="string" value="Adwaita-dark"/>
<property name="IconThemeName" type="string" value="Papirus-Dark"/></property>
<property name="Gtk" type="empty"><property name="FontName" type="string" value="Inter 10"/></property></channel>
XML

# Apply wallpaper on whatever screen the computer has. Runs once per user so it
# does not undo a wallpaper they pick later.
cat > "$H/.config/anvil-wallpaper.sh" <<'SH'
#!/bin/sh
marker="$HOME/.config/anvil-wallpaper-done"
[ -f "$marker" ] && exit 0
sleep 3
# monitor names vary (Virtual1, eDP-1, HDMI-1...) and some versions use monitor0, so set both
for m in $(xrandr | awk '/ connected/{print $1}') 0; do
  p=/backdrop/screen0/monitor$m/workspace0
  xfconf-query -c xfce4-desktop -p "$p/last-image" -n -t string -s /usr/share/backgrounds/anvil.png
  xfconf-query -c xfce4-desktop -p "$p/image-style" -n -t int -s 5
done
touch "$marker"
SH
# shellcheck disable=SC2016  # $HOME must stay literal in the .desktop file
printf '[Desktop Entry]\nType=Application\nName=Anvil wallpaper\nExec=sh -c "sh $HOME/.config/anvil-wallpaper.sh"\n' > "$H/.config/autostart/anvil.desktop"

[ -n "$ANVIL_ISO" ] || chown -R "$U:" "$H/.config"
[ -n "$ANVIL_ISO" ] || pkill -u "$U" xfconfd || true
rm -rf "$H/.cache/sessions"
echo "Anvil OS theme installed. Restart now."
