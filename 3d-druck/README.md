**Deutsch** · [English](README.en.md)

# Smart Garden – 3D-Druck: Gehäuse und Lampenbogen

Parametrisches OpenSCAD-Modell für einen Rahmen um einen Edelstahl-GN-Behälter, mit Pflanzdeckel, zwei Seitenmodulen für die Technik und einem steckbaren Lampenbogen. Es gibt zwei Vorlagen: **GN 1/6, 100 mm** (Standard, passend zum HENDI-Behälter) und **GN 1/2, 150 mm**.

Aufbau Schritt für Schritt: [`docs/aufbauanleitung.md`](../docs/aufbauanleitung.md).

![Ansicht GN 1/6](ansicht_gn1_6.png)

## Aufbau

- **Optik (Riffeln)**: Rahmen, Seitenmodule und Außendeckel tragen außen eine 2 mm dicke Haut mit senkrechten Riffeln, oben ein glattes Band (14 mm), unten ein glatter Sockel (8 mm). Die Rillen haben 45°-Flanken und laufen oben und unten mit 45° aus, darum drucken auch die liegend gedruckten Module und Deckel ohne Stützen. Die Fugen zwischen Rahmen, Modul und Außendeckel liegen jeweils in einer Rille und fallen kaum auf. Die Haut sitzt nur außen auf: Alle Innenmaße, Lochachsen, Platinenlage und der Lampenbogen sind unverändert. Bei GN 1/6 sind die Module so breit wie der Rahmen, das Gerät wirkt wie ein durchgehender Block. Mit `flutes = false` gibt es die glatte Version. Farbvorschlag aus den Bildern: Terrakotta für Rahmen und Module, Creme für Deckel und Bogen.
- **Rahmen**: Der GN-Behälter hängt mit seinem Rollrand auf einer umlaufenden Auflage im Rahmen, wie in einem Bain-Marie. Die Auflage hat unten eine 45°-Fase und druckt ohne Stützen. 10 mm Luft unter dem Behälterboden. An den langen Seiten sind Griffmulden zum Herausheben.
- **Deckel**: Liegt auf dem Rollrand, bündig mit der Rahmenoberkante, und verdunkelt das Wasser gegen Algen. Er hat Löcher für die Pflanzkörbe (mit 45°-Senkung für die Fase unter dem Korbrand), einen Nachfüllport mit Stopfen, ein 25-mm-Loch für den Schwimmerhalter `float_stalk` und ein 7-mm-Loch für den DS18B20.
- **Seitenmodule (2 gleiche Teile)**: Links und rechts angeschraubt. Oben sitzt die Steckhülse für den Lampenbogen. Innen liegt die Steuerplatine mit aufgestecktem Seeed XIAO ESP32C3 (66 × 40 mm, 4 × M3 im Abstand 59 × 33 mm, ca. 16 mm hoch) auf 5-mm-Abstandshaltern am Boden. Die Unterkante mit DC-Buchse und Klemmen zeigt zum Außendeckel: Die DC-Buchse sitzt hinter einem 11-mm-Loch im Deckel, die Klemmen sind nach Abnehmen des Deckels gut erreichbar. Die USB-C-Buchse des XIAO liegt an einem Fenster (16 × 12 mm) in der vorderen Modulwand. Die Klebeantenne des XIAO kommt innen an den Kunststoffdeckel. Zur Rahmenseite bleiben ca. 15 mm für die Kabel vom Deckel. Der Außendeckel wird verschraubt; seine Lüftungsschlitze liegen unsichtbar im Grund der Rillen. Rechts sitzt die Steuerplatine, links der AHT20/SHT40 hinter den Lüftungsschlitzen, weit weg von der LED-Wärme. Das linke Modul hat dasselbe Fenster und kann mit Klebeband oder einem Stopfen verschlossen werden.
- **Kabelweg**: Kerben in Rahmen, Deckel und Modul liegen übereinander. Die Sensorkabel laufen vom Deckel direkt ins rechte Modul, das LED-Kabel läuft innen durch den hohlen Bogen nach unten ins Modul.
- **Lampenbogen**: Hohlprofil, gesteckt aus Pfosten, Bogenecken und Querträger mit Steckverbindern, gesichert mit M3-Schrauben. Der Pfosten rastet in 3 Höhenstufen mit einer quer gesteckten M3- bzw. M4-Schraube. Eine 100-mm-Verlängerung ist optional. Der LED-Träger nimmt ein Alu-Profil 17 × 8 mm mit 150 mm langer LED-Leiste auf und wird mit zwei Senkkopfschrauben unter den Querträger geschraubt, bevor das Profil hineinkommt. Bei GN 1/6 ist der Querträger kürzer als die LED-Leiste; das Kabelloch sitzt darum unten im geraden Ende der rechten Bogenecke.

## Maße

| | GN 1/6 (Standard) | GN 1/2 |
|---|---|---|
| Behälter (Flansch) | 176 × 162 × 100 mm | 325 × 265 × 150 mm |
| Rahmen außen (mit Riffelhaut) | 185 × 175 × 116 mm | 340 × 280 × 166 mm |
| Gesamtbreite mit Modulen und Außendeckeln | ca. 314 mm | ca. 465 mm |
| Gesamthöhe | ca. 380 mm | ca. 470 mm |
| LED-Unterkante über Deckel | 216 / 236 / 256 mm | 242 / 267 / 292 mm |
| mit Verlängerung | +100 mm | +100 mm |
| Pflanzplätze | 2 | 8 |
| Rahmen und Deckel geteilt? | nein, je 1 Teil | ja, je 4 Viertel, **werkzeuglos gesteckt** |
| Pumpe | nein (Kratky) | ja, Verteiler `pump_hub` in der Deckelmitte |

## GN 1/2: Stecksystem ohne Schrauben

![Stecksystem GN 1/2](stecksystem_gn1_2.png)

Bei der großen Vorlage (`gn = "1/2"`, schaltet `tl = true`) wird nichts geschraubt:

- **Rahmenviertel**: An jeder Fuge sitzt innen an der Wand ein Block mit senkrechtem **Schwalbenschwanz**.
  Jedes Viertel hat eine Feder und eine Nut (reihum), die Nut hat unten einen Boden als Anschlag. Alles
  wird senkrecht von oben gesteckt; der Behälterrand liegt zusätzlich auf allen vier Vierteln.
- **Deckelviertel**: runde **Puzzle-Nasen** in der Platte, darunter ein 1,5-mm-Boden im Nachbarteil, der
  die Nase trägt. Die Rippen unter den Fugen bleiben zur Versteifung.
- **Seitenmodule**: zwei Schwalbenschwanz-**Schienen** außen am Rahmen, passende Nuten innen im Modul
  (unten offen). Das Modul wird von oben aufgeschoben.
- **Außendeckel**: vier **Rastzungen** mit kleiner Nase, Mulden in den Modulwänden.
- **Steuerplatine**: liegt auf vier 3-mm-Zapfen statt Schrauben.
- **Lampenbogen**: Die Steckverbinder `plug` haben federnde Zungen mit **Rastnasen**, die in die
  vorhandenen 3,3-mm-Löcher der Profile einrasten. Die Höhenraste nimmt einen gedruckten **Steckstift**
  (`lock_pin`, 6 mm, Ende geschlitzt mit Rastwulst).
- **LED-Träger**: zwei Rinnen für zwei Alu-Profile, gehalten von zwei **Klammern** (`led_clip`), die über den
  Querträger gedrückt werden und unter der Trägerplatte einrasten.
- **Pumpe**: Verteiler `pump_hub` (Zapfen für Schlauch 8/12 mm, 8 Ausgänge für 4/6 mm) und Schwimmerhalter
  `float_stalk` (hält den Schwimmer so tief, dass „leer“ erst bei ca. 3 cm Restwasser kommt). Der Pflanzkorb
  hat bei GN 1/2 eine Kerbe im Rand für den Tropfschlauch.

Das Spiel aller Steckverbindungen steht oben in `fit` (0,2 mm je Seite). Geprüft ist nur am Rechner, dass
sich keine Teile überschneiden; gedruckt wurde noch nichts. Erst ein Viertel-Paar zur Probe drucken.

## Teileliste (je Vorlage im Ordner `stl_gn1_6/` bzw. `stl_gn1_2/`)

| Datei | Anzahl | Hinweis |
|---|---|---|
| `frame` bzw. `frame_q1..q4` | 1 bzw. 4 | stehend, ohne Stützen. Viertel werden gesteckt |
| `lid` bzw. `lid_q1..q4` | 1 bzw. 4 | Oberseite aufs Bett. Viertel werden wie ein Puzzle gesteckt |
| `side_module` | 2 | auf der Innenseite liegend |
| `module_cover` | 2 | Außendeckel, Lüftungsschlitze in den Rillen. GN 1/6: Riffeln nach oben. GN 1/2: Riffeln aufs Bett, Rastzungen nach oben (Brim empfohlen) |
| `post` | 2 | liegend. GN 1/2: 240 mm, diagonal auf 250er-Bett |
| `post_ext` | 0 oder 2 | optional, für hohe Pflanzen (+2 `plug`) |
| `bend` | 2 | flach |
| `bar` bzw. `bar_l` + `bar_r` | 1 bzw. 2 | liegend |
| `plug` | 4 (GN 1/2: 5) | Steckverbinder, hohl für Kabel |
| `led_carrier` | 1 | Rinne nach oben |
| `plug_fill` | 1 | Stopfen Nachfüllport |
| `lock_pin` | nur GN 1/2: 2 | flach, Steckstift der Höhenraste |
| `led_clip` | nur GN 1/2: 2 | flach, Klammern für den LED-Träger |
| `pump_hub` | nur GN 1/2: 1 | Zapfen nach unten, ohne Stützen |
| `float_stalk` | 1 | stehend, Kragen unten. Hält den Schwimmer tief im Behälter |
| `net_pot` | je Pflanzplatz | Pflanzkorb für Kokos-Quelltöpfe (Ø 34 mm trocken), Boden aufs Bett |
| `plug_pot` | nach Bedarf | Blindstopfen für leere Pflanzlöcher |

**Material:** PETG oder ASA, nicht PLA (Feuchtigkeit, Wärme der LED, UV). Rahmen und Module 3 Wände, 20 % Gyroid. Deckel lichtdicht drucken: Ein heller Deckel wie auf den Bildern geht nur, wenn keine Taschenlampe durchscheint (z. B. 100 % Füllung), sonst dunkle Farbe nehmen. Die Riffeln verstecken Schichtlinien; matte Filamente sehen am besten aus.

**Schrauben (GN 1/6):** Modul an Rahmen 4 × M3 × 10 mit Mutter je Modul. Außendeckel 4 × M3 × 8 (Blechschraube oder Gewindeeinsatz). Höhenraste 2 × M3 × 35 mit Mutter. Bogen-Verbinder 8 × M3 × 6. LED-Träger 2 × M3 × 8 Senkkopf. Steuerplatine 4 × M3 × 8 (Blechschraube in die Abstandshalter). Dazu M10-Mutter vom Schwimmer.

## Annahmen, bitte prüfen

0. **Steuerplatine**: Maße nach Platinenentwurf mit XIAO ESP32C3 (`hardware/`, PR #11). Lage und Höhe der USB-C-Buchse stammen aus Seeed-Angaben, nicht gemessen. Nach dem Bestücken prüfen und bei Bedarf `usb_pos`/`usb_win` bzw. `dc_pos` anpassen.

1. **Behältermaße**: Die Flanschmaße sind GN-Norm. Korpusmaße, Konizität und die Höhe des Rollrands (6 mm) sind geschätzt. Bitte am echten Behälter nachmessen und oben in `smart_garden.scad` eintragen, vor allem die Flansch-Außenmaße und die Korpusbreite direkt unter dem Rand.
2. **Druckbett**: Das Modell teilt alles über 220 mm (`bed = 220`). Bei einem größeren Drucker den Wert anpassen.
3. **Anzucht**: Kokos-Quelltöpfe (z. B. Plantura, Ø 34 mm trocken, gequollen ca. 36 bis 40 mm) im gedruckten Pflanzkorb `net_pot` (innen 39,8 mm unten, 42,8 mm oben, 50 mm tief). Gekaufte 2"-Netztöpfe (Ø 50 mm) passen weiterhin ins 47-mm-Loch. Bei GN 1/6 hängt der Korbboden ca. 56 mm über dem Behälterboden: zum Start so weit füllen, dass der Quelltopf unten im Wasser steht (ca. 1,1 l), danach sinkt der Pegel wie bei Kratky gewollt.
4. **Stabilität GN 1/6**: Der Bogen ist knapp 380 mm hoch bei 171 mm Standtiefe. Das reicht für 6 W LED und Kräuter. Für Kinder- oder Katzenhaushalte lieber Gummifüße oder eine Bodenplatte ergänzen.
5. **LED-Träger**: Er ist auf das Alu-Profil 17 × 8 mm aus dem Hardware-Dokument ausgelegt. Bei einem anderen Profil `led_prof_w`/`led_prof_h` ändern.

## Anpassen und neu exportieren

```bash
openscad -D 'gn="1/6"' -D 'part="frame"' -o frame.stl smart_garden.scad
openscad -D 'gn="1/6"' -o ansicht.png smart_garden.scad   # Gesamtansicht
```

Alle Teilnamen stehen am Ende der `.scad`-Datei. `post_pos` (0 bis 2) wählt die Höhenstufe für die Vorschau.
