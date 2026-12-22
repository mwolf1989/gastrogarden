**Deutsch** · [English](README.en.md)

# 3D-Druck: Gehäuse und Lampenbogen

Ein parametrisches OpenSCAD-Modell für einen Rahmen um einen Edelstahl-GN-Behälter, mit Pflanzdeckel, zwei Seitenmodulen für die Technik und einem steckbaren Lampenbogen. Es gibt zwei Vorlagen: **GN 1/6, 100 mm** (Standard, passend zum HENDI-Behälter) und **GN 1/2, 150 mm**.

Aufbau Schritt für Schritt: [`docs/aufbauanleitung.md`](../docs/aufbauanleitung.md).

![Ansicht GN 1/6](ansicht_gn1_6.jpg)

## Drei Stile zur Wahl

![Apple, Braun und Riffel](stile.jpg)

| Stil | Ordner GN 1/6 | Ordner GN 1/2 | Kurz |
|---|---|---|---|
| **Apple** (Standard) | `stl_gn1_6/` | `stl_gn1_2/` | hell, weiche Rundungen, runder Bogen, abgesetzte Module |
| **Braun** | `stl_gn1_6_braun/` | `stl_gn1_2_braun/` | hellgraue Quader mit kleinen Kanten, schlanker Rechteckbogen, Lochraster, oranger Farbpunkt `dot` |
| **Riffel** | `stl_gn1_6_riffel/` | `stl_gn1_2_riffel/` | senkrechte Riffeln, älteres System mit Schrauben, Hülsen und Querschraube bzw. `lock_pin` |

Jeder Ordner enthält einen vollständigen Satz. Stile nicht mischen: Rahmen, Module, Außendeckel und Bogenteile passen nur im selben Stil zusammen. Auch Deckel, Blende und Lampenhaube unterscheiden sich bei GN 1/6 leicht. Pflanzkörbe, Blindstopfen, Schwimmerhalter, `relay_tray` und `gauge_ring` sind bei allen gleich. Auseinanderhalten lassen sich die Rahmen an der Seite, an der die Module sitzen: Apple hat dort links und rechts runde, 5 mm vorstehende Wülste (GN 1/6: 195 mm lang), Braun ist dort ganz glatt (GN 1/6: 185 mm), Riffel hat außen Riffeln. Ein Braun-Modul auf dem Apple-Rahmen liegt auf den Wülsten auf und steht ab. Alle Varianten lassen sich mit [`pruefung/pruefen.sh`](pruefung/README.md) auf Passform prüfen. Apple und Braun nutzen dieselbe Technik (Rastdeckel, Distanzringe, Rastnoppen am Bogen). Riffel bei GN 1/6 braucht zusätzlich Schrauben: Außendeckel 8 × M3 × 8, Höhenraste 2 × M3 × 35 mit Mutter, Bogen-Verbinder 8 × M3 × 6. Im Modell wählt man den Stil mit `look = "apple"`, `"braun"` oder `"riffel"`.

**Braun im Detail:** Oben nur 1,5 mm Rundung, unten 3 mm Fase als Schattenkante. Bei GN 1/6 sind die Module so breit wie der Rahmen, eine feine V-Fuge trennt die drei Blöcke. Bogenprofil 13 × 22 mm (GN 1/2: 20 × 32 mm), enge Ecken. Lochraster vorne an den Modulen und oben im Außendeckel. Der Farbpunkt `dot` (Ø 6 mm) wird in Orange gedruckt und vorne ins rechte Modul gedrückt (GN 1/6: das Modul ohne Fenster). Farbvorschlag: Hellgrau für das Gehäuse, Anthrazit für Deckel und Bogen.

## Aufbau

**Vorne und hinten:** Bei GN 1/6 stehen die Pflanzen vorne, die Technik liegt hinten unter einer Blende. Von vorne gesehen sitzt die Steuerplatine im **linken** Modul (USB-C-Fenster hinten), der Luftsensor im rechten. Bei GN 1/2 ist es andersherum: Platine **rechts**, USB-C-Fenster vorne.

![Rückseite GN 1/6](rueck_gn1_6.jpg)

- **Optik (`look = "apple"`, Standard)**: ein heller Block mit weichen Kanten. Oben eine 6-mm-Rundung, unten eine 2-mm-Fase als Schattenfuge, die Seitenmodule mit 12 mm Eckradius. Der Rahmen hat runde Ecken, die Module (140 mm breit) sind schmaler und sitzen abgesetzt an den Stirnseiten, bei beiden Größen gleich. Rahmen und Module haben eine 5 mm dicke Außenhaut, darum ist das Gerät bei GN 1/6 181 mm tief. Die Außendeckel sitzen bündig in einer flachen Vertiefung und rasten ohne Schrauben ein. Der Lampenbogen hat ein D-Profil (vorne rund, hinten flach) und große Bogenradien (GN 1/6: 55 mm, GN 1/2: 65 mm); alle Rast- und Steckverbindungen liegen auf der Rückseite. Alles druckt ohne Stützen: Rundungen zeigen nach oben, unten sind 45°-Fasen, Hohlräume haben ein 45°-Dach. Innenmaße, Platine, Behälterauflage, Schwimmerhalter und Pflanzkörbe sind unverändert. `look = "riffel"` ergibt die Riffel-Version, jeder andere Wert die alte glatte Version. Farbvorschlag aus den Bildern: Weiß oder Hellgrau für das Gehäuse, Silbergrau für den Bogen; matte Filamente sehen am besten aus.
- **Rahmen**: Der GN-Behälter hängt mit seinem Rollrand auf einer umlaufenden Auflage im Rahmen, wie in einem Bain-Marie. Die Auflage hat unten eine 45°-Fase und druckt ohne Stützen. 10 mm Luft unter dem Behälterboden. An den langen Seiten sind Griffmulden zum Herausheben.
- **Deckel**: Liegt auf dem Rollrand, bündig mit der Rahmenoberkante, und verdunkelt das Wasser gegen Algen. Er hat Löcher für die Pflanzkörbe (mit 45°-Senkung für die Fase unter dem Korbrand), einen Nachfüllport mit Stopfen, ein 25-mm-Loch für den Schwimmerhalter `float_stalk` und ein 7-mm-Loch für den DS18B20. Bei GN 1/6 ist er rundum 4,5 mm kleiner als die Rahmenöffnung, damit der Edelstahlrand sichtbar bleibt. Vier Stege halten ihn in der Mitte, flache Taschen an den Ecken der Unterseite lassen Platz für die Prägungen im Behälterrand.
- **Blende (`lid_cover`, nur GN 1/6)**: Eine 13 mm hohe Abdeckung hinten auf dem Deckel. Sie versteckt Schwimmerhalter, Fühler und Kabel, ihre schrägen Enden decken die Kabelkerben ab. Das Einfüllrohr führt durch den Deckel, der Stopfen `plug_fill` schließt oben bündig ab. Zum Warten einfach abheben.
- **Seitenmodule**: Bei GN 1/2 zwei gleiche Teile, bei GN 1/6 links `side_module` und rechts `side_module_lite` (ohne USB-Fenster). Links und rechts angeschraubt (GN 1/2: aufgeschoben). Oben sitzt eine 70 mm tiefe Steckhülse für den Lampenbogen (GN 1/2: 80 mm). Innen liegt die Steuerplatine mit aufgestecktem Seeed XIAO ESP32C3 (66 × 40 mm, 4 × M3 im Abstand 59 × 33 mm, ca. 16 mm hoch) auf 5-mm-Abstandshaltern am Boden. Die Unterkante mit DC-Buchse und Klemmen zeigt zum Außendeckel: Die DC-Buchse sitzt hinter einem 11-mm-Loch im Deckel, die Klemmen sind nach Abnehmen des Deckels gut erreichbar. Die USB-C-Buchse des XIAO liegt an einem Fenster (16 × 12 mm) in der Modulwand, bei GN 1/6 hinten, bei GN 1/2 vorne. Die Klebeantenne des XIAO kommt innen an den Kunststoffdeckel. Zur Rahmenseite bleiben ca. 15 mm für die Kabel vom Deckel. Der Außendeckel rastet mit vier Zungen ein; zum Abnehmen an der Fingermulde unten ziehen. Sein Lochraster oben ist die Lüftung. Der AHT20/SHT40 sitzt im anderen Modul hinter dem Lochraster, weit weg von der LED-Wärme. Bei GN 1/2 hat dieses Modul dasselbe Fenster und kann mit Klebeband oder einem Stopfen verschlossen werden.
- **Kabelweg**: Kerben in Rahmen und Modul (GN 1/2: auch im Deckel) liegen übereinander. Die Sensorkabel laufen vom Deckel direkt ins Modul mit der Platine, bei GN 1/6 unter der Blende. Das LED-Kabel läuft innen durch den hohlen Bogen nach unten ins Modul.
- **Lampenbogen**: Hohlprofil, gesteckt aus Pfosten, Bogenecken und Querträger. Die Steckverbinder `plug` rasten mit Keilnasen in die Löcher auf der Rückseite der Profile, ohne Schrauben. Quetschrippen an den Seiten gleichen Maßschwankungen beim Druck aus (Grundspiel 0,3 mm). Verdrehschutz: Eine V-Rippe innen im Profil (Seite zur Bogenmitte) passt nur in die Nut des Steckverbinders, kurze Rillen hinten an jedem Ende zeigen diese Seite. Die Pfosten haben an beiden Enden ein Rastloch, der linke wird umgedreht eingesetzt. Prüfung: [`pruefung/bogen.sh`](pruefung/README.md). Die Höhe stellt man mit 0, 1 oder 2 gedruckten Distanzringen (`post_spacer`, 20 mm, GN 1/2: 25 mm) ein, die vor dem Pfosten in die Hülse fallen. Eine 100-mm-Verlängerung ist optional. Der LED-Träger (bei GN 1/6 eine geschlossene Haube in der Breite des Bogens) nimmt ein Alu-Profil 17 × 8 mm mit 150 mm langer LED-Leiste auf und wird mit zwei Senkkopfschrauben (Abstand 60 mm) unter den Querträger geschraubt, bevor das Profil hineinkommt (GN 1/2: zwei Klammern). Bei GN 1/6 ist der Querträger kürzer als die LED-Leiste; das Kabelloch sitzt darum unten in der linken Bogenecke.

## Maße

| | GN 1/6 (Standard) | GN 1/2 |
|---|---|---|
| Behälter (Flansch) | 176 × 162 × 100 mm | 325 × 265 × 150 mm |
| Rahmen außen | 195 × 181 × 116 mm (Ecken umgreifen die Module) | 336 × 286 × 166 mm |
| Gesamtbreite mit Modulen und Außendeckeln | ca. 305 mm | ca. 456 mm |
| Gesamthöhe | ca. 380 mm | ca. 470 mm |
| LED-Unterkante über Deckel | 216 / 236 / 256 mm | 242 / 267 / 292 mm |
| mit Verlängerung | +100 mm | +100 mm |
| Pflanzplätze | 2 | 8 |
| Rahmen und Deckel geteilt? | nein, je 1 Teil | ja, je 4 Viertel, werkzeuglos gesteckt |
| Pumpe | nein (Kratky) | ja, Verteiler `pump_hub` in der Deckelmitte |

## GN 1/2: Stecksystem ohne Schrauben

![Stecksystem GN 1/2](stecksystem_gn1_2.png)

Bei der großen Vorlage (`gn = "1/2"`, schaltet `tl = true`) wird nichts geschraubt:

- **Rahmenviertel**: An jeder Fuge sitzt innen an der Wand ein Block mit senkrechtem Schwalbenschwanz.
  Die Nuten sind unten offen, jedes Viertel wird von oben aufgeschoben. Reihenfolge q1 (zwei Federn),
  q2, q3, q4 (zwei Nuten); der Behälterrand liegt zusätzlich auf allen vier Vierteln.
- **Deckelviertel**: runde Puzzle-Nasen in der Platte, darunter ein 1,5-mm-Boden im Nachbarteil, der
  die Nase trägt. Einlegen in der Reihenfolge q1 (nur Böden), q2, q4, q3 (zwei Nasen). Die Rippen unter den Fugen bleiben zur Versteifung.
- **Seitenmodule**: zwei Schwalbenschwanz-Schienen außen am Rahmen, passende Nuten innen im Modul
  (unten offen). Das Modul wird von oben aufgeschoben.
- **Außendeckel**: vier Rastzungen mit kleiner Nase, Mulden in den Modulwänden.
- **Steuerplatine**: liegt auf vier 3-mm-Zapfen statt Schrauben.
- **Lampenbogen**: Die Steckverbinder `plug` haben federnde Zungen mit Keilnasen, die in die
  vorhandenen 3,3-mm-Löcher der Profile einrasten. Die Höhe stellen gedruckte Distanzringe (`post_spacer`) in der Hülse ein.
- **LED-Träger**: zwei Rinnen für zwei Alu-Profile, gehalten von zwei Klammern (`led_clip`), die über den
  Querträger gedrückt werden und unter der Trägerplatte einrasten.
- **Pumpe**: Verteiler `pump_hub` (Zapfen für Schlauch 8/12 mm, 8 Ausgänge für 4/6 mm) und Schwimmerhalter
  `float_stalk` (hält den Schwimmer so tief, dass „leer“ erst bei ca. 3 cm Restwasser kommt). Der Pflanzkorb
  hat bei GN 1/2 eine Kerbe im Rand für den Tropfschlauch.

Das Spiel aller Steckverbindungen steht oben in `fit` (0,2 mm je Seite). Geprüft ist nur am Rechner, dass
sich keine Teile überschneiden; gedruckt wurde noch nichts. Erst ein Viertel-Paar zur Probe drucken.

## Teileliste (Apple; Braun und Riffel siehe „Drei Stile“)

| Datei | Anzahl | Hinweis |
|---|---|---|
| `frame` bzw. `frame_q1..q4` | 1 bzw. 4 | stehend, ohne Stützen. Viertel werden gesteckt |
| `lid` bzw. `lid_q1..q4` | 1 bzw. 4 | Oberseite aufs Bett. Viertel werden wie ein Puzzle gesteckt |
| `lid_cover` | nur GN 1/6: 1 | Blende über der Technik, Oberseite aufs Bett |
| `side_module` | 1 (GN 1/2: 2) | auf der Innenseite liegend. GN 1/6: links, dazu rechts 1 × `side_module_lite` |
| `module_cover` | 1 (GN 1/2: 2) | GN 1/6: links, dazu rechts 1 × `module_cover_blind_lite`. Außendeckel, Sichtseite aufs Bett, Rastzungen nach oben |
| `post` | 2 | liegend, flache Rückseite aufs Bett. 235 mm (GN 1/2: 260 mm), diagonal aufs Bett |
| `dot` | nur Braun: 1 | oranger Farbpunkt, flach |
| `post_spacer` | 0 bis 4 | Distanzring für die Höhenstufe, je Pfosten 0, 1 oder 2 |
| `post_ext` | 0 oder 2 | liegend, optional, für hohe Pflanzen (+2 `plug`) |
| `bend` | 2 | flach |
| `bar` bzw. `bar_l` + `bar_r` | 1 bzw. 2 | liegend, flache Rückseite aufs Bett |
| `plug` | 4 (GN 1/2: 5) | Steckverbinder, hohl für Kabel (Spiel 0,3 mm, Riffel 0,2 mm) |
| `passtest/` | vorab | `fit_test` + `plug_spiel_02/03/04` (2/3/4 Kerben = 0,2/0,3/0,4 mm Spiel): erst testen, dann die passende Stufe statt `plug` drucken |
| `led_carrier` | 1 | wie in der Datei: Rinne nach oben, bei Apple GN 1/6 Öffnung nach unten |
| `plug_fill` | 1 | Stopfen Nachfüllport, Unterseite aufs Bett |
| `led_clip` | nur GN 1/2: 2 | flach, Klammern für den LED-Träger |
| `pump_hub` | nur GN 1/2: 1 | Zapfen nach unten, ohne Stützen |
| `float_stalk` | 1 | stehend, Kragen unten. Hält den Schwimmer tief im Behälter |
| `relay_tray` | (1) | nur [Lite-Variante](../docs/lite.md): Trägerplatte fürs Relaisboard statt Steuerplatine, flach |
| `gauge_ring` | (1) | nur Lite: hält einen Hydrokultur-Wasserstandsanzeiger im 25-mm-Loch statt `float_stalk`, Kragen unten |
| `…_lite` | – | ersetzen bei Lite die gleichnamigen Teile: `lid_lite` (ohne Fühlerloch), `lid_cover_lite` (GN 1/6, Loch für den Wasserstandsanzeiger), `side_module_lite` (ohne USB-Fenster), `module_cover_lite` (Hülse für DC-Buchse, GN 1/6 links, GN 1/2 rechts), `module_cover_blind_lite` (gegenüber). Export mit `-D lite=true`, Details in [lite.md](../docs/lite.md) |
| `net_pot` | je Pflanzplatz | Pflanzkorb für Kokos-Quelltöpfe (Ø 34 mm trocken), Boden aufs Bett |
| `plug_pot` | nach Bedarf | Blindstopfen für leere Pflanzlöcher |

**Material:** PETG oder ASA, nicht PLA (Feuchtigkeit, Wärme der LED, UV). Rahmen und Module 3 Wände, 20 % Gyroid. Deckel lichtdicht drucken: Ein heller Deckel wie auf den Bildern geht nur, wenn keine Taschenlampe durchscheint (z. B. 100 % Füllung), sonst dunkle Farbe nehmen. Für die Apple-Optik sehen matte helle Filamente am besten aus; die Rundungen oben brauchen keine Stützen, aber eine feine Schichthöhe (0,15 mm) macht sie glatter.

**Schrauben (GN 1/6):** Modul an Rahmen 4 × M3 × 10 mit Mutter je Modul. Außendeckel, Höhenstufen und Bogen-Verbinder brauchen keine Schrauben mehr. LED-Träger 2 × M3 × 8 Senkkopf. Steuerplatine 4 × M3 × 8 (Blechschraube in die Abstandshalter). Dazu M10-Mutter vom Schwimmer.

## Annahmen, bitte prüfen

0. **Steuerplatine**: Maße nach Platinenentwurf mit XIAO ESP32C3 (`hardware/`, PR #11). Lage und Höhe der USB-C-Buchse stammen aus Seeed-Angaben, nicht gemessen. Nach dem Bestücken prüfen und bei Bedarf `usb_pos`/`usb_win` bzw. `dc_pos` anpassen.

1. **Behältermaße**: Die Flanschmaße sind GN-Norm. Korpusmaße, Konizität und die Höhe des Rollrands (6 mm) sind geschätzt. Bitte am echten Behälter nachmessen und oben in `smart_garden.scad` eintragen, vor allem die Flansch-Außenmaße und die Korpusbreite direkt unter dem Rand.
2. **Druckbett**: Das Modell teilt alles über 220 mm (`bed = 220`). Bei einem größeren Drucker den Wert anpassen.
3. **Anzucht**: Kokos-Quelltöpfe (z. B. Plantura, Ø 34 mm trocken, gequollen ca. 36 bis 40 mm) im gedruckten Pflanzkorb `net_pot` (innen 39,8 mm unten, 42,8 mm oben, 50 mm tief). Gekaufte 2"-Netztöpfe (Ø 50 mm) passen weiterhin ins 47-mm-Loch. Bei GN 1/6 hängt der Korbboden ca. 56 mm über dem Behälterboden: zum Start so weit füllen, dass der Quelltopf unten im Wasser steht (ca. 1,1 l), danach sinkt der Pegel wie bei Kratky gewollt.
4. **Stabilität GN 1/6**: Der Bogen ist knapp 380 mm hoch bei 171 mm Standtiefe. Das reicht für 6 W LED und Kräuter. Vier Gummifüße (ca. Ø 12 × 4 mm) unter den Rahmenecken gehören dazu, für Kinder- oder Katzenhaushalte lieber zusätzlich eine Bodenplatte ergänzen.
5. **LED-Träger**: Er ist auf das Alu-Profil 17 × 8 mm aus dem Hardware-Dokument ausgelegt. Bei einem anderen Profil `led_prof_w`/`led_prof_h` ändern.

## Anpassen und neu exportieren

```bash
openscad -D 'gn="1/6"' -D 'part="frame"' -o frame.stl smart_garden.scad
openscad -D 'gn="1/6"' -o ansicht.png smart_garden.scad   # Gesamtansicht
```

Alle Teilnamen stehen am Ende der `.scad`-Datei. `post_pos` (0 bis 2) wählt die Höhenstufe für die Vorschau.
