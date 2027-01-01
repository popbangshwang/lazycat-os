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

# 1. Ensure "noctalia" is autostarted under [general]
active = re.search(r'(?m)^[ \t]*autostart[ \t]*=[ \t]*(\[[^\n]*\])', text)
if active:
    if '"noctalia"' not in active.group(1) and "'noctalia'" not in active.group(1):
        new_list = active.group(1)[:-1].rstrip()
        sep = "" if new_list == "[" else ", "
        replacement = f'autostart = {new_list}{sep}"noctalia"]'
        text = text[:active.start()] + replacement + text[active.end():]
else:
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
        general = re.search(r'(?m)^[ \t]*\[general\][ \t]*\n', text)
        if general:
            text = (
                text[:general.end()]
                + 'autostart = ["noctalia"]\n'
                + text[general.end():]
            )
        else:
            text = '[general]\nautostart = ["noctalia"]\n\n' + text

# 2. Include ~/.config/umbriel/noctalia.toml so theme colors can be swapped/synced
#    without overriding them from this main config file.
inc_line = 'files = ["~/.config/umbriel/noctalia.toml"]'
if "noctalia.toml" not in text:
    opt = re.search(r'(?m)^([ \t]*\[include\.optional\][ \t]*\n)([ \t]*files[ \t]*=[ \t]*\[\s*\])', text)
    if opt:
        text = text[:opt.start(2)] + inc_line + text[opt.end(2):]
    else:
        opt_hdr = re.search(r'(?m)^[ \t]*\[include\.optional\][ \t]*\n', text)
        if opt_hdr:
            text = text[:opt_hdr.end()] + inc_line + '\n' + text[opt_hdr.end():]
        else:
            text = f'[include.optional]\n{inc_line}\n\n' + text

# 3. Subtle border width and rounded corners (kept before [appearance.blur] for valid TOML)
if not re.search(r'(?m)^[ \t]*\[appearance\][ \t]*$', text):
    appearance_block = (
        '[appearance]\n'
        'border_width = 1\n'
        'corner_radius = 10\n\n'
    )
    blur = re.search(r'(?m)^[ \t]*\[appearance\.blur\][ \t]*$', text)
    if blur:
        text = text[:blur.start()] + appearance_block + text[blur.start():]
    else:
        text = text + '\n' + appearance_block

# Validate TOML syntax before writing
tomllib.loads(text)
dst.write_text(text, encoding="utf-8")
print(f"Wrote {dst} with noctalia autostart, theme include, and subtle borders.")
PY
