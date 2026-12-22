#!/bin/bash
# Lampenbogen: Huelsen passen nur in richtiger Lage, Teile fuer links und rechts gleich (ca. 1 min).
set -e
cd "$(dirname "$0")"
OUT=${OUT:-/tmp/gg_bogen}; mkdir -p "$OUT"; export OUT
for g in 16 12; do for L in apple braun riffel; do for w in A_post A_bend B_bend B_bar B_barflip A_postWrong bendsym postsym cable; do
  echo "$g $L $w"; done; done; done |
xargs -P"$(nproc)" -L1 bash -c 'openscad -D "gn=\"1/${0:1}\"" -D "look=\"$1\"" -D "part=\"none\"" -D "what=\"$2\"" -o "$OUT/$0_$1_$2.stl" bogen.scad >/dev/null 2>&1 || : > "$OUT/$0_$1_$2.stl"'
python3 -I bogen.py "$OUT"
