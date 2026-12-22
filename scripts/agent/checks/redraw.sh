# Moving a line at 150% used to leave a row of pixels from the old glyphs.
# Compare incremental edits with the same text after a layout change.
source "$ROOT/scripts/agent/checks/lib.sh"
wlr-randr --output HEADLESS-1 --custom-mode 1920x1200 --scale 1.5
# Separate rows keep a tall glyph from masking a shorter one's redraw bounds.
cat >"$VAULT/redraw.md" <<'NOTE'
- hello []
- hello []

       abcdefghijklmnopqrstuvwxyz
       ABCDEFGHIJKLMNOPQRSTUVWXYZ
       0123456789
       !"#$%&'()*+,-./:;<=>?@[\]^_`{|}~
       i j f t
       g p q y
       __ | [] {} ()
       ####
                     ////
       [[[[
                     \\\\
       ]]]]
                     ||||
       ÀÉÖÇ ß ñ ø é
       Ελληνικά Привет
       日本語 한글
       ↔ ∫ √ ≠ ∞ ✓
       ┌─┐ ║ ░▒▓█

# Heading
- [x] **bold** _italic_ `code`
NOTE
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

# Skip the blinking cursor and the tab bar.
capture() { grim -t ppm -g '65,70 480x560' "$OUT/$1.ppm"; }
capture moved
sample='gyp[]_Q{|}'
vin type "$sample"
wait_q .cursor.column "$((3 + ${#sample}))"
settle
keys=()
for ((i = 0; i < ${#sample}; i++)); do keys+=(key BackSpace); done
vin "${keys[@]}"
wait_q .cursor.column 3
settle
capture erased

# Moving the files pane twice forces GTK to repaint the same region from scratch.
repaint() {
    vin key F9
    settle
    vin key F9
    settle
    capture "$1"
}
repaint repainted

# Deleting each row separately exercises narrower redraw bounds than shifting
# a block of text. Keep the original line breaks and check the blank rows.
vin key Escape type '12G0'
wait_q .cursor.line 12
for i in {1..6}; do vin type D key Down; done
wait_q .cursor.line 18
settle
capture cleared
repaint cleared-ref

check "moving and erasing text leave no stale pixels at 150%" python3 - "$OUT" <<'PY'
from pathlib import Path
import sys

def pixels(name):
    return (Path(sys.argv[1]) / name).read_bytes().split(b"\n", 3)[3]

repainted = pixels("repainted.ppm")
if max(repainted) - min(repainted) < 16:
    sys.exit("no text in capture")
# Fractional scaling can round individual colour channels differently.
for step, reference in (("moved", repainted), ("erased", repainted),
                        ("cleared", pixels("cleared-ref.ppm"))):
    edited = pixels(f"{step}.ppm")
    delta = max(abs(a - b) for a, b in zip(edited, reference, strict=True))
    if delta > 2:
        sys.exit(f"{step} text differs from repaint by up to {delta}")
PY
