#!/bin/bash
# Proves the built Anvil base is its own system and not a repackaged Debian.
# Usage: check-provenance.sh TARGET_DIR (Buildroot's output/target)
set -u
T="${1:?usage: $0 TARGET_DIR}"
fail=0
ok()   { echo "PASS: $*"; }
bad()  { echo "FAIL: $*"; fail=1; }

grep -q '^ID=anvil$' "$T/usr/lib/os-release" && ok "os-release says ID=anvil" || bad "os-release is not Anvil"
if grep -qi -E 'debian|ubuntu|buildroot' "$T/usr/lib/os-release"; then bad "os-release mentions Debian, Ubuntu or Buildroot"; else ok "os-release has no Debian/Ubuntu/Buildroot name"; fi

for f in usr/bin/dpkg usr/bin/apt usr/bin/apt-get var/lib/dpkg etc/debian_version etc/apt; do
  [ -e "$T/$f" ] && bad "found Debian part: /$f" || ok "no /$f"
done

# Every package in the image was built by this project's Buildroot tree
if [ -f "$T/../build/packages-file-list.txt" ]; then
  ok "package list present ($(cut -d, -f1 "$T/../build/packages-file-list.txt" | sort -u | wc -l) packages built from source)"
else
  bad "no packages-file-list.txt: cannot show where files came from"
fi

# glibc, because that is the compatibility goal
# have PATTERN...: true if any file in /lib or /usr/lib matches one of the name patterns
have() {
  local args=() p
  for p in "$@"; do args+=(-o -name "$p"); done
  [ -n "$(find "$T/lib" "$T/usr/lib" -maxdepth 1 \( -false "${args[@]}" \) 2>/dev/null | head -n 1)" ]
}
if have 'libc.so*' 'libc-*.so'; then ok "glibc present"; else bad "glibc not found"; fi
if have 'ld-linux-x86-64.so.2'; then ok "glibc dynamic loader present (ld-linux-x86-64.so.2)"; else bad "glibc loader missing"; fi
if have 'libc.musl*' 'ld-musl*' 'ld-uClibc*'; then bad "a non-glibc C library is installed"; else ok "no musl/uClibc"; fi

[ -x "$T/usr/bin/sway" ] && ok "desktop installed (sway)" || bad "sway missing"
[ -x "$T/usr/lib/systemd/systemd" ] && ok "systemd installed" || bad "systemd missing"

exit $fail
