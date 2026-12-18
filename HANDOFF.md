# Anvil OS: handover

## Goal
My own OS called Anvil that looks like design/ (ANVIL replaces ORBIT on the boot screen).
Must run Discord, Steam, Roblox and Minecraft Java. Should build as an ISO, have a
new-user setup screen and get updates without reinstalling. The temporary UI must be easy to replace.

## Decisions
- Base: Debian 13 (Linux kernel) with Xfce. A from-scratch kernel was discussed and left as a
  possible side project, because it could not realistically run these apps.
- Apps come from Flathub: Steam, Sober (Roblox, unofficial), Discord.
- PS5 game support is out of scope.

## My setup
Dell Latitude E6540, i7-4610M, 8 GB RAM, Windows host, VirtualBox VM. I am in New Zealand.
Debian + Xfce is installed in the VM (user "a", sudo works). Guest Additions commands were run;
shared clipboard and shared folder were not confirmed working. I moved files with wormhole.app.
I was about to run the scripts from ~/Downloads. No result has been confirmed.

## Files
- myos-setup.sh: installs Steam, Sober, Discord system-wide
- anvil-theme.sh: wallpaper, taskbar, boot and sign-in screens (ANVIL_ISO=1 for ISO builds)
- anvil-welcome-install.sh: first-login app picker
- anvil-updater-install.sh REPO_URL: runs new updates/*.sh from a public repo, as root
- build-iso.sh REPO_URL: live-build ISO
- updates/001-first.sh: first update

## Status
Scripts have only had a syntax check (bash -n). None is confirmed to work.

## To do
1. Run and fix the scripts in the VM, then compare with the design.
2. Put this folder in a public GitHub repo "anvil-os".
3. Add a GitHub Actions workflow that builds the ISO (not written yet).
4. Test the ISO, including installing it, in an empty VM.

## Anvil base (own distro track)
Goal (decided 2026-12-18): a from-scratch distro on the Linux kernel, glibc compatible, not Debian-derived.
`anvil-base/` is a Buildroot external tree: glibc, Linux kernel, systemd, sway desktop, Anvil branding, built as a
BIOS-bootable live ISO. `build-base.yml` builds it, checks it contains no Debian parts
(`anvil-base/board/anvil/check-provenance.sh`), boots it in QEMU and checks that systemd and sway start.
Signs in automatically as `anvil` on tty1; tty2 is a text login (root / anvil). Dev passwords only.
Missing: browser, Flatpak (needed for Steam, Discord, Roblox), installer, EFI, Wi-Fi, lock screen, GUI file manager, package manager.
Mockups of the screens are in design/screens/ and are NOT screenshots.
The Debian-based scripts above are only a preview until the base can do what they do.

## Untested
See TESTING.md for the checklist of everything that has not been run on a real system.

## Known gaps
- Lock screen with big clock is not built; "Search apps" box is only a menu button.
- Steam taskbar button only finds the system-wide install, not the welcome screen's per-user one.
- ISO installer and theming for new users are untested.
