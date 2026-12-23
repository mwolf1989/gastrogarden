**Deutsch** · [English](README.en.md)

# Bearbeitbare Quelle: GN 1/6

Das kleine Gehäuse in allen drei Stilen, passend zu den STL-Dateien in `stl_gn1_6*`.

| Ordner | Inhalt |
|---|---|
| `step/` | `gn1_6_apple.step`, `gn1_6_braun.step`, `gn1_6_riffel.step`: ganzer Garten zusammengebaut, jedes Teil ein eigener Körper, dazu vereinfachte Kaufteile (Behälter, Platine, LED-Leisten). Für Lite zusätzlich `lid_cover_lite_<stil>.step` , `lamp_hood_lite_<stil>.step`, `led_tab_lite.step` und `relay_tray.step` |
| `partdown/` | parametrische Quelle aller Teile (Textdateien) |

**STEP** öffnet jedes gängige CAD-Programm, zum Beispiel FreeCAD (kostenlos). Darin lassen sich einzelne Teile ändern und neu als STL exportieren. Die Maße sind aber feste Flächen, keine Parameter.

**Partdown** ist die CAD-Sprache der „3D Builds“ in Claude, daraus ist der Entwurf entstanden. Nur dort lassen sich die Parameter neu berechnen. Ein freies Programm dafür kennen wir nicht. Lesen kann man die Dateien trotzdem mit jedem Texteditor, alle Maße stehen mit Kommentar darin.

- `behaelter.part.txt`: Maße des GN-Behälters. Gehäuse, Deckel und Abdeckung richten sich danach.
- `gehaeuse.part.txt`, `deckel.part.txt` usw.: Form je Teil. `stil` ist 0 (Riffel), 1 (Apple) oder 2 (Braun). Die Dateien `*_apple` und `*_braun` setzen nur Stil, Farbe und Druckangaben.
- `lage.part.txt`: wo jedes Teil sitzt.
- `main.asm.txt`: alle drei Gärten. `auswahl` zeigt einen davon, `stufe` ist die Lampenhöhe, `lite` schaltet auf die Lite-Version um.

Passt dein Behälter nicht zu den angenommenen Maßen und du kannst das Modell nicht selbst ändern: bitte ein Issue mit den gemessenen Werten aufmachen.

| Quelle | STL |
|---|---|
| `gehaeuse` | `housing` |
| `deckel` | `lid` |
| `konsole` | `lid_cover`, mit `lite = 1` `lid_cover_lite` |
| `rueckwand` | `back_panel` |
| `pfosten` | `post` |
| `lampenarm` | `arm` |
| `verbinder` | `connector`, mit `play` 0,1 bzw. 0,3 mm `passtest/connector_play_01` und `_03` |
| `lampe` | `lamp_hood` |
| `klemmplatte` | `led_clamp` |
| `lampe_lite` | `lamp_hood_lite` |
| `haltelasche` | `led_tab_lite` |
| `distanz` | `post_spacer_6`, `_26`, `_46` (`stufe` 0, 1, 2) |
| `stopfen` | `plug_fill` |
| `farbpunkt` | `dot` |
| `relais_traeger` | `relay_tray` |

`net_pot`, `plug_pot`, `float_stalk` und `gauge_ring` kommen unverändert aus [`smart_garden.scad`](../smart_garden.scad).
