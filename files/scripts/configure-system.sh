#!/usr/bin/env bash
set -euo pipefail

# Compile system dconf defaults (dark mode, GTK/icon/cursor themes).
# Note: Fedora's /usr/lib/pam.d/greetd already includes pam_gnome_keyring.so.
if command -v dconf >/dev/null && [[ -d /etc/dconf/db/local.d ]]; then
  dconf update
  echo "Updated system dconf database."
fi
