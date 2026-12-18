# Untested items

Nothing below has been run on a real system. The scripts pass ShellCheck, and the workflow passes actionlint. The theme script and update loop were run only in a sandbox with apt stubbed out.
Tick each box once you have checked it in a VM, or on real hardware where noted.

## ISO build (GitHub Actions)
- [ ] The workflow's first run finishes. Expect to adjust live-build options or the 90 minute timeout.
- [ ] The `anvil-os-iso` artifact downloads and the checksum matches.

## Boot and install (empty VM)
- [ ] The ISO boots in BIOS and EFI modes.
- [ ] The Anvil boot splash shows: logo, ANVIL text and spinner.
- [ ] The installer runs to the end and the installed system boots.
- [ ] The theme, panel and wallpaper carry over to the installed system and to new users.
- [ ] The sign-in screen shows the Anvil background, dark theme and Inter font.
- [ ] `/etc/default/grub.d/anvil.cfg` is honoured and `quiet splash` is set after install.

## Desktop
- [ ] The Xfce panel loads from the generated `xfce4-panel.xml`: bottom bar, whisker menu, 4 launchers, task list, tray, volume, clock.
- [ ] The wallpaper is applied once, with the monitor names Debian 13 uses.
- [ ] The Files, Firefox and Terminal launchers appear. The Steam launcher works for system and per-user installs.
- [ ] Compare the result with `design/OS_Desktop_Look_Ideas-selection.pdf`.

## Welcome screen
- [ ] The dialogs appear on first login of an installed system and not in the live session.
- [ ] Choosing apps installs them per-user and the progress dialog closes on its own.
- [ ] A failed install shows the error and leaves `~/anvil-welcome.log`.
- [ ] It does not reappear after finishing, and `anvil-welcome --again` works.

## Apps
- [ ] Steam installs from Flathub and launches.
- [ ] Discord installs from Flathub and launches.
- [ ] Sober (Roblox) installs and launches. It needs real GPU Vulkan support, so test on hardware, since VirtualBox may not work.
- [ ] Minecraft Java: no script installs it yet.

## Updates
- [ ] `anvil-update.timer` is enabled and fires after 3 minutes, then every 6 hours.
- [ ] A new `updates/NNN-*.sh` pushed to the repo runs once on a installed system.
- [ ] A failing update stops the run and is retried next time.
- [ ] `flatpak update` runs for system-wide apps. Per-user apps from the welcome screen are not updated yet.
- [ ] Security: updates run as root from the repo, so keep push access to it tight.

## Not built yet
- [ ] Lock screen with the big clock
- [ ] A real "Search apps" box
- [ ] Minecraft Java install

## Anvil base (anvil-base/, Buildroot)
Checked here: every setting in the defconfig is accepted by Buildroot 2025.02 (a script compared the requested settings with what Buildroot kept). The provenance check passed on fake trees and failed correctly on Debian parts. Group setup in `users.table` parsed. Nothing was built.
- [ ] build-base.yml finishes (first run is slow, a few hours; Mesa, sway and systemd are built from source)
- [ ] "Prove it is not a repackaged Debian" passes on the real build output
- [ ] The QEMU boot checks pass ("Startup finished", then "anvil-session: sway is up")
- [ ] The ISO boots in VirtualBox and the desktop appears on its own
- [ ] Sway starts with software rendering (WLR_RENDERER=pixman). If it fails, look at boot.log, then try /etc/anvil/session.env
- [ ] The `anvil` user exists with password `anvil` (the password hashing step could not run here)
- [ ] Keyboard, mouse and DHCP network work in VirtualBox
- [ ] Super+D opens the launcher and each entry in `/etc/anvil/apps` starts
- [ ] The bar shows network, volume and time; volume keys change PipeWire volume
- [ ] The wallpaper and colors look like `design/screens/05-desktop-stage1.png`
- [ ] tty2 gives a text login if the desktop fails
- [ ] Not built yet: browser, Flatpak, installer, EFI boot, Wi-Fi, lock screen, GUI file manager, package manager
