# Anvil OS

A from-scratch Linux distribution: its own system built on the stock Linux kernel and glibc, with its own desktop. It is **not** built from Debian packages.

> Status: early. Nothing here has been booted on a real machine yet. See `TESTING.md` for what is and is not verified.

## The two tracks

| | `anvil-base/` (the real distro) | Debian preview (`build-iso.sh`) |
|---|---|---|
| What it is | Built from source with Buildroot: glibc, Linux kernel, systemd, sway desktop | A Debian 13 install with an Anvil theme on top |
| Debian inside? | No. A CI check fails the build if it finds dpkg, apt, `/etc/debian_version`, or a non-glibc C library | Yes, it is a Debian remix |
| Workflow | `build-base.yml` | `build-iso.yml` |
| Use it for | The product | Trying the look and the Steam/Roblox/Discord setup today |

The Debian preview exists only because it works now. The goal is the base.

## What the base has today (Stage 1)

- Linux kernel + glibc + systemd, branded Anvil OS (`/etc/os-release` says `ID=anvil`)
- Wayland desktop: sway, bottom bar, wallpaper, `foot` terminal, app launcher (Super+D)
- PipeWire audio, Mesa software graphics (plus VirtualBox/QEMU GPU drivers)
- Tools: bash, nano, htop, Midnight Commander (files), git, ssh, curl, wget
- A live ISO (BIOS boot) that CI builds and boots in QEMU

Sign-in on tty1 is automatic (user `anvil`). A text login on tty2 (`root` / `anvil`) is the way back in. These passwords are for development only.

## What it does not have yet

A web browser, Flatpak (so no Steam, Discord or Roblox yet), an installer, EFI boot, Wi-Fi, a lock screen, a graphical file manager, a package manager. These are the next stages. Flatpak and a browser are the big ones: Buildroot has no recipe for either, so they need to be written.

## Screens

These are **design mockups**, not screenshots. They come from `design/OS_Desktop_Look_Ideas-selection.pdf` and the Stage 1 sway config. Regenerate with `python3 design/screens/make-mockups.py`.

| | |
|---|---|
| ![Boot splash](design/screens/01-boot-splash.png) | ![Lock screen](design/screens/02-lock-screen.png) |
| ![Sign-in](design/screens/03-sign-in.png) | ![Desktop, design target](design/screens/04-desktop-design-target.png) |
| ![Stage 1 desktop](design/screens/05-desktop-stage1.png) | ![Stage 1 launcher](design/screens/06-launcher-stage1.png) |

Screens 1 to 4 are the design target. Screens 5 and 6 show what the current sway config is meant to produce today.

## Building

Push to GitHub and the workflows build the ISOs. For the base, the first build takes a few hours; later ones are faster because sources are cached.
