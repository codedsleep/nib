# Moving a line at 150% used to leave a row of pixels from the old glyphs.
# Compare the incremental edit with the same text after a layout change.
source "$ROOT/scripts/agent/checks/lib.sh"
wlr-randr --output HEADLESS-1 --custom-mode 1920x1200 --scale 1.5
printf '%s\n' '- hello []' '- hello []' >"$VAULT/redraw.md"
open_note redraw.md
if [[ $(q .panels.files) == true ]]; then vin key F9; fi
if [[ $(q .panels.right) == true ]]; then vin key F8; fi
focus_editor
settle
vin type 'ggA'
settle
vin key Return
wait_q .cursor.line 2
settle
# Skip the blinking cursor and the tab bar. Moving the files pane twice
# forces GTK to repaint the same region from scratch.
grim -t ppm -g '65,70 225x100' "$OUT/edited.ppm"
vin key F9
settle
vin key F9
settle
grim -t ppm -g '65,70 225x100' "$OUT/repainted.ppm"

check "moving text leaves no stale pixels at 150%" python3 - "$OUT" <<'PY'
from pathlib import Path
import sys

def pixels(name):
    return (Path(sys.argv[1]) / name).read_bytes().split(b"\n", 3)[3]

edited = pixels("edited.ppm")
repainted = pixels("repainted.ppm")
if max(repainted) - min(repainted) < 16:
    sys.exit("no text in capture")
# Fractional scaling can round individual colour channels differently.
delta = max(abs(a - b) for a, b in zip(edited, repainted, strict=True))
if delta > 2:
    sys.exit(f"largest channel difference was {delta}")
PY
