[Deutsch](README.md) · **English**

# Fit check

`./pruefen.sh` exports every part of all twelve variants (Apple, Braun, Riffel × GN 1/6, GN 1/2 × normal, Lite) in installed position and checks them against each other: in the final position and along the assembly path (module onto the frame or onto the rails, outer cover into the module, post into its socket, lid and container from above). Needs `openscad` and `pip install trimesh manifold3d`, takes about 5 minutes on 4 cores.

Intended hits (snap bumps, snap tabs, pins) are listed at the top of `analyze.py`. Anything else is a fault.

As of 2026-12-06: no faults. Not covered: GN 1/2 frame and lid quarters (checked in PR 25), arch connectors, real dimensions of the control board and relay board.
