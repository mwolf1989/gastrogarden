**Deutsch** · [English](README.en.md)

# Passformprüfung

> **GN 1/6:** Die Skripte prüfen das OpenSCAD-Modell, bei GN 1/6 also noch das **alte** Gehäuse mit zwei Seitenmodulen. Das neue
> Gehäuse (`stl_gn1_6*`, Quelle in [`quelle_gn1_6/`](../quelle_gn1_6/README.md)) wurde am 23. Dezember 2026 getrennt im CAD geprüft: keine
> Überschneidungen in allen drei Stilen, normal und Lite. `net_pot`, `plug_pot`, `float_stalk` und `gauge_ring` wurden gegen die neuen Teile gerechnet, auch ohne Treffer.

`./pruefen.sh` exportiert alle Teile aller zwölf Varianten (Apple, Braun, Riffel × GN 1/6, GN 1/2 × normal, Lite) in Einbaulage und prüft sie gegeneinander: in Endlage und auf dem Montageweg (Modul an den Rahmen bzw. auf die Schienen, Außendeckel ins Modul, Pfosten in die Aufnahme, Deckel und Behälter von oben). Braucht `openscad` und `pip install trimesh manifold3d`, dauert auf 4 Kernen ca. 5 Minuten.

Gewollte Treffer (Rastnasen, Rastzungen, Zapfen) stehen oben in `analyze.py`. Alles andere ist ein Fehler.

`./bogen.sh` (ca. 1 Minute) prüft die Steckverbinder im Lampenbogen: Der Steckverbinder sitzt an Pfosten, Ecke und Querträger gleich (nur die Quetschrippen überlappen, die Rastnasen liegen in den Löchern). Verdreht, also mit LED-Löchern oben, kollidiert er mit der Rippe. Die Teile für links und rechts sind gleich.

Stand 2026-12-22: keine Fehler. Nicht abgedeckt: Rahmen- und Deckelviertel GN 1/2 (geprüft in PR 25), echte Maße von Platine und Relaisboard.
