#!/usr/bin/env bash
set -euo pipefail

# Compile system dconf defaults (dark mode, GTK/icon/cursor themes)
if command -v dconf >/dev/null && [[ -d /etc/dconf/db/local.d ]]; then
  dconf update
  echo "Updated system dconf database."
fi

# Enable gnome-keyring auto-unlock in /etc/pam.d/greetd without overwriting Fedora's file
PAM_GREETD="/etc/pam.d/greetd"
if [[ -f "$PAM_GREETD" ]] && ! grep -q "pam_gnome_keyring.so" "$PAM_GREETD"; then
  python3 - "$PAM_GREETD" <<'PY'
import re
import sys
from pathlib import Path

p = Path(sys.argv[1])
text = p.read_text(encoding="utf-8")

# Insert -auth optional pam_gnome_keyring.so after auth include system-local-login (or end of auth block)
if re.search(r'(?m)^auth\s+.*system-local-login', text):
    text = re.sub(
        r'(?m)^(auth\s+.*system-local-login[^\n]*\n)',
        r'\1-auth       optional     pam_gnome_keyring.so\n',
        text,
        count=1,
    )
else:
    text = text.rstrip('\n') + '\n-auth       optional     pam_gnome_keyring.so\n'

# Insert -session optional pam_gnome_keyring.so auto_start after session include system-local-login
if re.search(r'(?m)^session\s+.*system-local-login', text):
    text = re.sub(
        r'(?m)^(session\s+.*system-local-login[^\n]*\n)',
        r'\1-session    optional     pam_gnome_keyring.so auto_start\n',
        text,
        count=1,
    )
else:
    text = text.rstrip('\n') + '\n-session    optional     pam_gnome_keyring.so auto_start\n'

p.write_text(text, encoding="utf-8")
print(f"Patched {p} for gnome-keyring auto-unlock.")
PY
fi
