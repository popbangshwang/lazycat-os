#!/usr/bin/env bash
set -euo pipefail

SRC="/usr/share/umbriel/config.toml"
DST="/etc/xdg/umbriel/config.toml"

if [[ ! -f "$SRC" ]]; then
  echo "ERROR: $SRC not found (is umbriel installed?)" >&2
  exit 1
fi

mkdir -p "$(dirname "$DST")"

python3 - "$SRC" "$DST" <<'PY'
import re
import sys
import tomllib
from pathlib import Path

src, dst = Path(sys.argv[1]), Path(sys.argv[2])
text = src.read_text(encoding="utf-8")

# Check if an active autostart line already includes "noctalia"
active = re.search(r'(?m)^[ \t]*autostart[ \t]*=[ \t]*(\[[^\n]*\])', text)
if active:
    if '"noctalia"' not in active.group(1) and "'noctalia'" not in active.group(1):
        new_list = active.group(1)[:-1].rstrip()
        sep = "" if new_list == "[" else ", "
        replacement = f'autostart = {new_list}{sep}"noctalia"]'
        text = text[:active.start()] + replacement + text[active.end():]
else:
    # Prefer uncommenting an existing commented autostart line mentioning noctalia
    commented_noctalia = re.search(
        r'(?m)^[ \t]*#[ \t]*(autostart[ \t]*=[ \t]*\[[^\n]*noctalia[^\n]*\])',
        text,
    )
    if commented_noctalia:
        text = (
            text[:commented_noctalia.start()]
            + commented_noctalia.group(1)
            + text[commented_noctalia.end():]
        )
    else:
        # Fallback: insert autostart = ["noctalia"] right under [general]
        general = re.search(r'(?m)^[ \t]*\[general\][ \t]*\n', text)
        if general:
            text = (
                text[:general.end()]
                + 'autostart = ["noctalia"]\n'
                + text[general.end():]
            )
        else:
            text = '[general]\nautostart = ["noctalia"]\n\n' + text

# Validate TOML syntax before writing
tomllib.loads(text)
dst.write_text(text, encoding="utf-8")
print(f"Wrote {dst} with noctalia autostart enabled.")
PY
