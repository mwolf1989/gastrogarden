#!/bin/bash
# Passformpruefung aller Varianten: 3 Stile x 2 Groessen x normal/Lite.
# Exportiert jedes Teil in Einbaulage und rechnet Kollisionen und Einschubwege (analyze.py).
# Braucht openscad sowie python3 mit trimesh und manifold3d (pip install trimesh manifold3d).
set -e
cd "$(dirname "$0")"
OUT=${OUT:-/tmp/gg_pruefung}; mkdir -p "$OUT"
jobs() { for g in 16 12; do for L in apple braun riffel; do for lt in false true; do
  if [ $lt = false ]; then P="frame lid gn modR modL covR covL board postR postL spacerR bendR bendL bar ledc ledprof sensor deck cap pots"
  else P="lid modR modL covR covL board sensor deck"; fi
  for p in $P; do echo "$g $L $lt $p"; done; done; done; done; }
export OUT
jobs | xargs -P"$(nproc)" -L1 bash -c 'o="$OUT/$0_$1_$2_$3.stl"; [ -s "$o" ] || openscad -D "gn=\"1/${0:1}\"" -D "look=\"$1\"" -D "lite=$2" -D "part=\"none\"" -D "cpart=\"$3\"" -o "$o" check.scad >/dev/null 2>&1 || true'
python3 -I analyze.py "$OUT"
