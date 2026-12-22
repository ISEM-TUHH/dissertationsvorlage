#!/usr/bin/env bash
# Baut die Gutachterfassung: DIN A4, Deckblatt "vorgelegte Dissertation",
# ohne Umschlag (macOS/Linux). Aufruf aus dem Wurzelordner:
#     ./template/gutachten.sh
#
# Einzelheiten: siehe gutachten.ps1 - beide Skripte tun dasselbe.

set -euo pipefail
hier="$(cd "$(dirname "$0")" && pwd)"
wurzel="$(dirname "$hier")"
py="$(command -v python3 || command -v python)"
inhalt="inhalt"
[ -d "$wurzel/inhalt" ] || inhalt="inhalt-vorlage"
cd "$wurzel/$inhalt"
mkdir -p build ../build/Gutachterversion
ziel="../build/Gutachterversion/dissertation.pdf"
werkzeuge="../template/innenteil/tools"

echo "Satz der Gutachterfassung (doppelseitig, RGB) ..."
typst compile --root .. --input "inhalt=$inhalt" --input fassung=eingereicht --input ausgabe=druck --input farbraum=rgb main.typ build/_satz-gutachten.pdf

echo "Auf DIN A4 bringen ..."
"$py" "$werkzeuge/a4_datei.py" build/_satz-gutachten.pdf "$ziel"

echo ""
"$py" "$werkzeuge/umbruch_pruefen.py" build/_satz-gutachten.pdf 1.2 || true
echo ""
beanstandet=0
"$py" "$werkzeuge/tuhh_pruefen.py" "$ziel" eingereicht || beanstandet=1
echo ""
"$py" "$werkzeuge/abgabe_pruefen.py" "$ziel" eingereicht || beanstandet=1
echo ""
"$py" "$werkzeuge/anlagen.py" ../build/Gutachterversion/Anlagen || beanstandet=1
if [ "$beanstandet" = 1 ]; then
  echo ""
  echo "Gebaut, aber noch nicht abgabereif - siehe [!!] oben: build/Gutachterversion/dissertation.pdf"
  exit 1
fi

echo ""
echo "Fertig: build/Gutachterversion/dissertation.pdf"
