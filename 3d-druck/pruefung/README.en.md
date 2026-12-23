[Deutsch](README.md) · **English**

# Fit check

> **GN 1/6:** the scripts check the OpenSCAD model, so on GN 1/6 still the **old** housing with two side modules. The new
> housing (`stl_gn1_6*`, source in [`quelle_gn1_6/`](../quelle_gn1_6/README.en.md)) was checked separately in CAD on 23 December 2026: no
> overlaps in all three styles, normal and Lite. `net_pot`, `plug_pot`, `float_stalk` and `gauge_ring` were calculated against the new parts, also without hits.

`./pruefen.sh` exports every part of all twelve variants (Apple, Braun, Riffel × GN 1/6, GN 1/2 × normal, Lite) in installed position and checks them against each other: in the final position and along the assembly path (module onto the frame or onto the rails, outer cover into the module, post into its socket, lid and container from above). Needs `openscad` and `pip install trimesh manifold3d`, takes about 5 minutes on 4 cores.

Intended hits (snap bumps, snap tabs, pins) are listed at the top of `analyze.py`. Anything else is a fault.

`./bogen.sh` (about 1 minute) checks the lamp arch connectors: the connector sits the same way in post, bend and cross bar (only the crush ribs overlap, the catches sit in the holes). Turned the wrong way, i.e. LED holes on top, it collides with the rib. Left and right parts are identical.

As of 2026-12-22: no faults. Not covered: GN 1/2 frame and lid quarters (checked in PR 25), real dimensions of the control board and relay board.
