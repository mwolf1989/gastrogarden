[Deutsch](README.md) · **English**

# Editable source: GN 1/6

The small housing in all three styles, matching the STL files in `stl_gn1_6*`.

| Folder | Contents |
|---|---|
| `step/` | `gn1_6_apple.step`, `gn1_6_braun.step`, `gn1_6_riffel.step`: the whole garden assembled, each part its own body, plus simplified bought parts (container, board, LED bars). For Lite also `lid_cover_lite_<style>.step`, `lamp_hood_lite_<style>.step`, `led_tab_lite.step` and `relay_tray.step` |
| `partdown/` | parametric source of all parts (text files, comments in German) |

**STEP** opens in any common CAD program, for example FreeCAD (free). You can change single parts there and export them as STL again. The dimensions are fixed surfaces, though, not parameters.

**Partdown** is the CAD language of "3D Builds" in Claude, where this design was made. Only there can the parameters be recalculated; we do not know of a free program for it. You can still read the files in any text editor; all dimensions are in there with comments.

- `behaelter.part.txt`: dimensions of the GN container. Housing, lid and cover follow them.
- `gehaeuse.part.txt`, `deckel.part.txt` and so on: shape of each part. `stil` is 0 (Riffel), 1 (Apple) or 2 (Braun). The files `*_apple` and `*_braun` only set style, colour and print settings.
- `lage.part.txt`: where each part sits.
- `main.asm.txt`: all three gardens. `auswahl` shows one of them, `stufe` is the lamp height, `lite` switches to the Lite version.

If your container does not match the assumed dimensions and you cannot change the model yourself, please open an issue with the measured values.

| Source | STL |
|---|---|
| `gehaeuse` (housing) | `housing` |
| `deckel` (lid) | `lid` |
| `konsole` (cover) | `lid_cover`, with `lite = 1` `lid_cover_lite` |
| `rueckwand` (back panel) | `back_panel` |
| `pfosten` (post) | `post` |
| `lampenarm` (lamp arm) | `arm` |
| `verbinder` (connector) | `connector`, with `play` 0.1 or 0.3 mm `passtest/connector_play_01` and `_03` |
| `lampe` (lamp) | `lamp_hood` |
| `klemmplatte` (clamp plate) | `led_clamp` |
| `lampe_lite` (Lite lamp) | `lamp_hood_lite` |
| `haltelasche` (holding tab) | `led_tab_lite` |
| `distanz` (spacer) | `post_spacer_6`, `_26`, `_46` (`stufe` 0, 1, 2) |
| `stopfen` (plug) | `plug_fill` |
| `farbpunkt` (colour dot) | `dot` |
| `relais_traeger` (relay tray) | `relay_tray` |

`net_pot`, `plug_pot`, `float_stalk` and `gauge_ring` come unchanged from [`smart_garden.scad`](../smart_garden.scad).
