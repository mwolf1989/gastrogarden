#!/bin/sh
# Rendert die Platine als PNG (Vorschau): ./render.sh ausgabe.png [Lagen]
LAYERS=${2:-F.Cu,B.Cu,F.Silkscreen,F.Courtyard,Edge.Cuts}
kicad-cli pcb export svg --page-size-mode 2 --layers "$LAYERS" --exclude-drawing-sheet -o /tmp/_gg.svg "$(dirname "$0")/gastrogarden.kicad_pcb" >/dev/null && rsvg-convert -w 1400 -b white /tmp/_gg.svg -o "$1"
