**Deutsch** · [English](README.en.md)

# 3D-Druck: Gehäuse und Lampe

Gehäuse für einen Edelstahl-GN-Behälter mit Pflanzdeckel, Platz für die Technik und Pflanzenlampe. Es gibt zwei Größen:

- **GN 1/6, 100 mm** (Standard, passend zum HENDI-Behälter): ein schmales Gehäuse, die Technik sitzt in einem Fach hinten.
- **GN 1/2, 150 mm**: Stecksystem mit zwei Seitenmodulen und Lampenbogen.

Aufbau Schritt für Schritt: [`docs/aufbauanleitung.md`](../docs/aufbauanleitung.md).

![Ansicht GN 1/6](ansicht_gn1_6.jpg)

> **Stand (23. Dezember 2026):** Der kleine Garten ist neu konstruiert. Das neue Gehäuse ist **noch nicht gedruckt**, alles hier ist nur am Computer geprüft. Teile der alten Version mit zwei Seitenmodulen passen nicht dazu, außer `net_pot`, `plug_pot`, `float_stalk` und `gauge_ring`. Wer die alte Version weiterbaut, findet ihre Dateien im [Stand vom 22. Dezember](https://github.com/mwolf1989/gastrogarden/tree/2cdf4268fe8211e7be5d1d4d6b0c8645c4c83901/3d-druck).

## Drei Stile zur Wahl

![Apple, Braun und Riffel, oben GN 1/6, unten GN 1/2](stile.jpg)

| Stil | Ordner GN 1/6 | Ordner GN 1/2 | Kurz |
|---|---|---|---|
| **Apple** (Standard) | `stl_gn1_6/` | `stl_gn1_2/` | hell, weiche Rundungen, runder Bogen |
| **Braun** | `stl_gn1_6_braun/` | `stl_gn1_2_braun/` | hellgraue Quader mit kleinen Kanten, schlanker Rechteckbogen, Lochraster, oranger Farbpunkt `dot` |
| **Riffel** | `stl_gn1_6_riffel/` | `stl_gn1_2_riffel/` | senkrechte Riffeln |

Jeder Ordner enthält einen vollständigen Satz. Stile nicht mischen: Pfosten, Arme und Hauben haben je Stil andere Eckradien.

**GN 1/6:** Alle drei Stile haben innen dieselbe Technik und dieselben Außenmaße. Gleich sind `connector`, `relay_tray` und `gauge_ring`, austauschbar auch Pflanzkörbe, Blindstopfen und Schwimmerhalter. Farbvorschlag aus den Bildern: Apple weiß mit silbergrauer Lampe, Braun hellgrau mit Anthrazit, Riffel creme mit Salbeigrün und orangem Stopfen.

**GN 1/2:** Apple und Braun nutzen dieselbe Technik (Rastdeckel, Distanzringe, Rastnoppen am Bogen). Riffel ist das ältere System mit Hülsen und `lock_pin`. Die Rahmen erkennt man an der Seite, an der die Module sitzen: Apple hat dort runde, 5 mm vorstehende Wülste, Braun ist ganz glatt, Riffel hat außen Riffeln. Bei Braun ist das Bogenprofil 20 × 32 mm mit engen Ecken. Farbvorschlag Braun: Hellgrau für das Gehäuse, Anthrazit für Deckel und Bogen, `dot` in Orange. Im OpenSCAD-Modell wählt man den Stil mit `look = "apple"`, `"braun"` oder `"riffel"`.

## Aufbau GN 1/6

Links und rechts gelten immer von vorne gesehen. **Vorne ist die Seite mit den Pflanzen.**

![Rückseite GN 1/6](rueck_gn1_6.jpg)

- **Gehäuse (`housing`)**: ein Teil statt Rahmen plus zwei Module. Der Behälter hängt mit seinem Rollrand auf einer umlaufenden Auflage, darunter 10 mm Luft bis zum Tisch. Die Mulden oben an beiden Seiten sind zum Herausheben des Behälters da. Zugleich sind sie der Überlauf: Zu viel Wasser soll dort nach außen laufen statt ins Technikfach. Unten an beiden Seiten sitzen Griffmulden zum Tragen.
- **Technikfach**: hinten im Gehäuse, 31 mm tief. Die Steuerplatine (66 × 40 mm, 4 × M3 im Abstand 59 × 33 mm) steht aufrecht links auf 5-mm-Abstandshaltern, rund 23 mm über dem Fachboden. Die USB-C-Buchse des XIAO zeigt nach oben und ist nach Abnehmen der Abdeckung erreichbar, die DC-Buchse zeigt zur Mitte. Im Boden sind drei Abläufe.
- **Rückwand (`back_panel`)**: wird ohne Schrauben von oben in zwei Nuten geschoben. Oben und unten hat sie Lüftungslöcher, unten in der Mitte eine offene Kerbe für das Netzteilkabel. Der Netzstecker kann beim Öffnen stecken bleiben.
- **Pflanzdeckel (`lid`)**: liegt auf dem Rollrand und verdunkelt das Wasser. Er hat zwei 47-mm-Löcher für die Pflanzkörbe, ein 30-mm-Loch für das Einfüllrohr, ein 25-mm-Loch für `float_stalk` und ein 7-mm-Loch für den DS18B20. Rundum bleiben 4,5 mm Stahlrand sichtbar.
- **Abdeckung (`lid_cover`)**: eine 13 mm hohe Haube vom Pflanzdeckel bis über das Technikfach. Sie versteckt Schwimmerhalter, Fühler und Kabel, führt das Gießwasser durch ein Rohr am Kabelraum vorbei und hält die Rückwand in ihren Nuten. Zum Warten einfach abheben.
- **Lampe**: Zwei Pfosten (`post`) stecken 76 mm tief im Gehäuse, darauf sitzen zwei Arme (`arm`) mit je einem Steckverbinder (`connector`). Sie tragen die Haube (`lamp_hood`) direkt über den Pflanzen. Alles ist von hinten mit Senkkopfschrauben gesichert. Die Haube nimmt **zwei** Alu-Profile 17 × 8 × 150 mm mit LED-Leiste auf, gehalten von drei geschraubten Klemmplatten (`led_clamp`), und hat Lüftungslöcher. Bei Lite gibt es dafür eine eigene Haube mit drei LED-Streifen. Verdrehschutz: Eine Rippe in Pfosten, Arm und Distanzstück passt nur in die Nut des Steckverbinders, kurze Rillen hinten zeigen die richtige Seite. Die LED-Kabel laufen durch den rechten Arm und Pfosten nach unten ins Technikfach.
- **Lampenhöhe**: Je Pfosten kommt genau ein Distanzstück unter den Pfosten: `post_spacer_6` (unterste Stufe), `post_spacer_26` oder `post_spacer_46`. Ohne Distanzstück treffen die Schrauben die Löcher nicht.

![Technikfach GN 1/6 ohne Rückwand und Abdeckung](technikfach_gn1_6.jpg)

![Lampe GN 1/6 von unten mit zwei LED-Leisten](lampe_gn1_6.jpg)

## Aufbau GN 1/2

Von vorne gesehen sitzt die Steuerplatine im **rechten** Modul, das USB-C-Fenster zeigt nach vorne.

- **Optik (`look = "apple"`, Standard)**: heller Block mit weichen Kanten, oben 6 mm Rundung, unten eine 2-mm-Fase als Schattenfuge. Die Seitenmodule (140 mm breit) sind schmaler als der Rahmen und sitzen abgesetzt an den Stirnseiten. Rahmen und Module haben eine 5 mm dicke Außenhaut. Der Lampenbogen hat ein D-Profil (vorne rund, hinten flach) und 65 mm Bogenradius; alle Rast- und Steckverbindungen liegen auf der Rückseite. Alles druckt ohne Stützen. `look = "riffel"` ergibt die Riffel-Version, jeder andere Wert die alte glatte Version.
- **Rahmen**: Der GN-Behälter hängt mit seinem Rollrand auf einer umlaufenden Auflage. 10 mm Luft unter dem Behälterboden. An den langen Seiten sind Griffmulden zum Herausheben.
- **Deckel**: liegt auf dem Rollrand, bündig mit der Rahmenoberkante. Er hat Löcher für die Pflanzkörbe, einen Nachfüllport mit Stopfen, ein 25-mm-Loch für den Schwimmerhalter `float_stalk` und ein 7-mm-Loch für den DS18B20.
- **Seitenmodule**: zwei gleiche Teile, links und rechts aufgeschoben. Oben sitzt eine 80 mm tiefe Steckhülse für den Lampenbogen. Innen liegt die Steuerplatine mit aufgestecktem Seeed XIAO ESP32C3 (66 × 40 mm, ca. 16 mm hoch) auf 5-mm-Abstandshaltern am Boden. Die Unterkante mit DC-Buchse und Klemmen zeigt zum Außendeckel: Die DC-Buchse sitzt hinter einem 11-mm-Loch im Deckel. Die USB-C-Buchse des XIAO liegt an einem Fenster (16 × 12 mm) in der Modulwand. Die Klebeantenne des XIAO kommt innen an den Kunststoffdeckel. Der Außendeckel rastet mit vier Zungen ein; zum Abnehmen an der Fingermulde unten ziehen. Sein Lochraster oben ist die Lüftung, dahinter sitzt der AHT20/SHT40. Das Fenster im anderen Modul kann mit Klebeband oder einem Stopfen verschlossen werden.
- **Kabelweg**: Kerben in Rahmen, Modul und Deckel liegen übereinander. Die Sensorkabel laufen vom Deckel direkt ins Modul mit der Platine. Das LED-Kabel läuft innen durch den hohlen Bogen nach unten ins Modul.
- **Lampenbogen**: Hohlprofil, gesteckt aus Pfosten, Bogenecken und Querträger. Die Steckverbinder `plug` rasten mit Keilnasen in die Löcher auf der Rückseite der Profile, ohne Schrauben. Quetschrippen an den Seiten gleichen Maßschwankungen beim Druck aus (Grundspiel 0,3 mm). Verdrehschutz: Eine V-Rippe innen im Profil (Seite zur Bogenmitte) passt nur in die Nut des Steckverbinders, kurze Rillen hinten an jedem Ende zeigen diese Seite. Die Pfosten haben an beiden Enden ein Rastloch, der linke wird umgedreht eingesetzt. Prüfung: [`pruefung/bogen.sh`](pruefung/README.md). Die Höhe stellt man mit 0, 1 oder 2 gedruckten Distanzringen (`post_spacer`, 25 mm) ein, die vor dem Pfosten in die Hülse fallen. Eine 100-mm-Verlängerung ist optional.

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
- **LED-Träger**: zwei Rinnen für zwei Alu-Profile, gehalten von zwei Klammern (`led_clip`), die über den
  Querträger gedrückt werden und unter der Trägerplatte einrasten.
- **Pumpe**: Verteiler `pump_hub` (Zapfen für Schlauch 8/12 mm, 8 Ausgänge für 4/6 mm) und Schwimmerhalter
  `float_stalk` (hält den Schwimmer so tief, dass „leer“ erst bei ca. 3 cm Restwasser kommt). Der Pflanzkorb
  hat bei GN 1/2 eine Kerbe im Rand für den Tropfschlauch.

Das Spiel aller Steckverbindungen steht oben in `fit` (0,2 mm je Seite). Geprüft ist nur am Rechner, dass
sich keine Teile überschneiden; gedruckt wurde noch nichts. Erst ein Viertel-Paar zur Probe drucken.

## Maße

| | GN 1/6 (Standard) | GN 1/2 |
|---|---|---|
| Behälter (Flansch) | 176 × 162 × 100 mm | 325 × 265 × 150 mm |
| Gehäuse bzw. Rahmen außen | 202 × 210 × 116 mm | 336 × 286 × 166 mm |
| Gesamtbreite | 202 mm | ca. 456 mm mit Modulen und Außendeckeln |
| Gesamthöhe mit Gummifüßen | ca. 355 / 375 / 395 mm je nach Stufe | ca. 470 mm |
| LED-Unterkante über Deckel | 218 / 238 / 258 mm | 242 / 267 / 292 mm |
| mit Verlängerung | – | +100 mm |
| Pflanzplätze | 2 | 8 |
| Gehäuse und Deckel geteilt? | nein, je 1 Teil | ja, je 4 Viertel, werkzeuglos gesteckt |
| Pumpe | nein (Kratky) | ja, Verteiler `pump_hub` in der Deckelmitte |

## Teileliste GN 1/6

Gilt für alle drei Stile. Die Dateien liegen schon so, wie sie aufs Bett gehören, und kommen ohne Stützen aus.

| Datei | Anzahl | Hinweis |
|---|---|---|
| `housing` | 1 | stehend. 202 × 210 mm: auf einem 220er-Bett bleiben 5 mm für einen Rand (Brim) |
| `lid` | 1 | Oberseite aufs Bett, 100 % Füllung, lichtdicht |
| `lid_cover` | 1 | Abdeckung, Oberseite aufs Bett |
| `back_panel` | 1 | flach |
| `post` | 2 | liegend |
| `arm` | 2 | liegend |
| `connector` | 2 | liegend, 100 % Füllung. Zuerst den Passtest machen |
| `passtest/` | vorab | `connector_play_01` und `connector_play_03`: gleicher Steckverbinder mit 0,1 bzw. 0,3 mm Spiel je Seite. `connector` hat 0,2 mm |
| `lamp_hood` | 1 | Öffnung nach unten |
| `led_clamp` | 3 | Klemmplatten für die Alu-Profile, flach, 100 % Füllung |
| `post_spacer_6`, `_26`, `_46` | je 2 der gewählten Stufe | Lampe unten, mittig oder oben |
| `plug_fill` | 1 | Stopfen für das Einfüllrohr |
| `float_stalk` | 1 | stehend, Kragen unten. Hält den Schwimmer tief im Behälter |
| `net_pot` | 2 | Pflanzkorb für Kokos-Quelltöpfe (Ø 34 mm trocken), Boden aufs Bett |
| `plug_pot` | nach Bedarf | Blindstopfen für ein leeres Pflanzloch |
| `dot` | nur Braun: 1 | oranger Farbpunkt, flach |
| `lid_cover_lite` | (1) | nur [Lite](../docs/lite.md), statt `lid_cover`: mit 24-mm-Loch für den Wasserstandsanzeiger |
| `relay_tray` | (1) | nur Lite: Träger fürs Relaisboard statt Steuerplatine |
| `lamp_hood_lite` | (1) | nur Lite, statt `lamp_hood`: 203 mm breit, für drei LED-Streifen auf Alu-Flachstange 40 × 2 × 150 mm |
| `led_tab_lite` | (3) | nur Lite, statt `led_clamp`: Haltelaschen, 100 % Füllung |
| `gauge_ring` | (1) | nur Lite, statt `float_stalk`: hält den Wasserstandsanzeiger im 25-mm-Loch, Kragen unten |

**Schrauben (GN 1/6), alle ohne Muttern, sie schneiden sich in den Kunststoff:**

| Wofür | Schraube | Anzahl |
|---|---|---|
| Gehäuse an Pfosten, Pfosten und Arme an Steckverbinder | M3 × 10 Senkkopf, besser Kunststoffschraube 3 × 10 Senkkopf | 6 |
| Lampenhaube an Arme | M3 × 8 Senkkopf (nicht länger, sonst ragt sie in den Kabelkanal) | 2 |
| LED-Profile: Klemmplatten an die Haube (Lite: Haltelaschen) | M3 × 8 Senkkopf | 3 |
| Steuerplatine | M3 × 8 (Lite: Relaisträger mit 4 × M3 × 8 Senkkopf) | 4 |

Dazu die M10-Mutter vom Schwimmer.

**Filament GN 1/6:** gerechnet ca. 770 g (Riffel), 790 g (Apple) bzw. 835 g (Braun) in ABS mit den Einstellungen unten. PETG ist schwerer, dort sind es ca. 940 bis 1020 g. Eine 1-kg-Rolle PETG kann also knapp nicht reichen.

## Teileliste GN 1/2 (Apple; Braun und Riffel siehe „Drei Stile“)

| Datei | Anzahl | Hinweis |
|---|---|---|
| `frame_q1..q4` | je 1 | stehend, ohne Stützen. Viertel werden gesteckt |
| `lid_q1..q4` | je 1 | Oberseite aufs Bett. Viertel werden wie ein Puzzle gesteckt |
| `side_module` | 2 | auf der Innenseite liegend |
| `module_cover` | 2 | Außendeckel, Sichtseite aufs Bett, Rastzungen nach oben |
| `post` | 2 | liegend, flache Rückseite aufs Bett. 260 mm, diagonal aufs Bett |
| `dot` | nur Braun: 1 | oranger Farbpunkt, flach |
| `post_spacer` | 0 bis 4 | Distanzring für die Höhenstufe, je Pfosten 0, 1 oder 2 |
| `post_ext` | 0 oder 2 | liegend, optional, für hohe Pflanzen (+2 `plug`) |
| `bend` | 2 | flach |
| `bar_l` + `bar_r` | je 1 | liegend, flache Rückseite aufs Bett |
| `plug` | 5 | Steckverbinder, hohl für Kabel (Spiel 0,3 mm, Riffel 0,2 mm) |
| `passtest/` | vorab | `fit_test` + `plug_spiel_02/03/04` (2/3/4 Kerben = 0,2/0,3/0,4 mm Spiel): erst testen, dann die passende Stufe statt `plug` drucken |
| `led_carrier` | 1 | wie in der Datei: Rinne nach oben |
| `led_clip` | 2 | flach, Klammern für den LED-Träger |
| `plug_fill` | 1 | Stopfen Nachfüllport, Unterseite aufs Bett |
| `pump_hub` | 1 | Zapfen nach unten, ohne Stützen |
| `float_stalk` | 1 | stehend, Kragen unten. Hält den Schwimmer tief im Behälter |
| `relay_tray` | (1) | nur [Lite-Variante](../docs/lite.md): Trägerplatte fürs Relaisboard statt Steuerplatine, flach |
| `gauge_ring` | (1) | nur Lite: hält einen Hydrokultur-Wasserstandsanzeiger im 25-mm-Loch statt `float_stalk`, Kragen unten |
| `…_lite` | – | ersetzen bei Lite die gleichnamigen Teile: `lid_q1_lite` … `lid_q4_lite` (ohne Fühlerloch), `side_module_lite` (ohne USB-Fenster), `module_cover_lite` (rechts, Hülse für DC-Buchse), `module_cover_blind_lite` (links). Export mit `-D lite=true`, Details in [lite.md](../docs/lite.md) |
| `net_pot` | je Pflanzplatz | Pflanzkorb für Kokos-Quelltöpfe (Ø 34 mm trocken), Boden aufs Bett |
| `plug_pot` | nach Bedarf | Blindstopfen für leere Pflanzlöcher |

**Material (beide Größen):** PETG, ASA oder ABS, nicht PLA (Feuchtigkeit, Wärme der LED, UV). Gehäuse, Rahmen und Module 3 Wände, 15 bis 20 % Gyroid. Pfosten, Arme und Steckverbinder bei GN 1/6 mit 4 Wänden, die Steckverbinder mit 100 % Füllung. Deckel lichtdicht drucken: Ein heller Deckel wie auf den Bildern geht nur, wenn keine Taschenlampe durchscheint (z. B. 100 % Füllung), sonst dunkle Farbe nehmen. Für die Apple-Optik sehen matte helle Filamente am besten aus; eine feine Schichthöhe (0,15 mm) macht die Rundungen glatter.

## Annahmen, bitte prüfen

0. **Steuerplatine**: Maße nach Platinenentwurf mit XIAO ESP32C3 (`hardware/`, PR #11). Lage und Höhe der USB-C-Buchse stammen aus Seeed-Angaben, nicht gemessen.
1. **Behältermaße**: Die Flanschmaße sind GN-Norm. Korpusmaße, Eckradien, Konizität und die Höhe des Rollrands (6 mm) sind geschätzt. Bitte vor dem Druck am echten Behälter nachmessen, vor allem die Flansch-Außenmaße und die Korpusbreite direkt unter dem Rand.
2. **Druckbett**: Alles passt auf 220 × 220 mm. Das Gehäuse GN 1/6 ist mit 210 mm das größte Einzelteil.
3. **Anzucht**: Kokos-Quelltöpfe (z. B. Plantura, Ø 34 mm trocken, gequollen ca. 36 bis 40 mm) im gedruckten Pflanzkorb `net_pot` (innen 39,8 mm unten, 42,8 mm oben, 50 mm tief). Gekaufte 2"-Netztöpfe (Ø 50 mm) passen weiterhin ins 47-mm-Loch. Bei GN 1/6 hängt der Korbboden ca. 56 mm über dem Behälterboden: zum Start so weit füllen, dass der Quelltopf unten im Wasser steht (ca. 1,1 l), danach sinkt der Pegel wie bei Kratky gewollt.
4. **Kippen GN 1/6**: Nur simuliert. Mit 600 ml Wasser blieben alle drei Stile bei 4,5 N Dauerdruck waagerecht oben an der Lampe stehen (rund 450 g), ab ca. 5 N kippten sie um. Leer hielten sie 3 N aus. Mit der breiteren Lite-Haube sind die Werte praktisch gleich. Vier Gummifüße (ca. Ø 12 × 4 mm) in den Mulden unter dem Gehäuse gehören dazu. Eine springende Katze oder ein ziehendes Kind kann ihn umwerfen, dort besser an die Wand oder auf eine Bodenplatte stellen.
5. **Lampe GN 1/6**: Berechnet ist eine Last von 50 N je Arm mit dem Ziel Sicherheit 2. Geschätztes Ergebnis: Arme 2,0 (Apple), 2,3 (Braun) und 2,3 (Riffel), Steckverbinder 2,0, Apple-Arm und Verbinder also ohne Reserve über dem Ziel. Der Halt der Schrauben im Kunststoff ist nicht geprüft. Den Garten darum an den Griffmulden tragen, nicht an der Lampe.
6. **Wärme GN 1/6**: Zwei Leisten geben zusammen ca. 12 W ab. Wie warm die Haube wird, ist weder gerechnet noch gemessen. Die ersten Stunden bei vollem Licht beobachten.
7. **Kabel GN 1/6**: Die Kabel beider Leisten müssen durch den Kanal im Steckverbinder (5,2 × 6,7 mm). Ob das mit den gekauften Kabeln passt, ist nicht ausprobiert. Die M3 × 10 vom Gehäuse in den Pfosten ragt innen ca. 1 mm vor: beim Eindrehen kein Kabel einklemmen.
8. **LED-Profil**: ausgelegt auf Alu-Profile 17 × 8 mm. Höchstens 17,4 mm breit.
9. **LED-Klemmen Lite**: angenommen sind 20 × 15 × 7 mm. Vor dem Druck von `lamp_hood_lite` messen.

## Anpassen und neu exportieren

**GN 1/6:** Die bearbeitbaren Dateien liegen in [`quelle_gn1_6/`](quelle_gn1_6/README.md), als STEP für jedes CAD-Programm und als parametrische Partdown-Quelle.

**GN 1/2 sowie `net_pot`, `plug_pot`, `float_stalk` und `gauge_ring`:** [`smart_garden.scad`](smart_garden.scad) (OpenSCAD):

```bash
openscad -D 'gn="1/2"' -D 'part="frame_q1"' -o frame_q1.stl smart_garden.scad
openscad -D 'gn="1/2"' -o ansicht.png smart_garden.scad       # Gesamtansicht
openscad -D 'gn="1/6"' -D 'part="gauge_ring"' -o gauge_ring.stl smart_garden.scad
```

Alle Teilnamen stehen am Ende der `.scad`-Datei. `post_pos` (0 bis 2) wählt die Höhenstufe für die Vorschau. Mit `gn="1/6"` und anderen Teilen erzeugt das Modell noch das **alte** kleine Gehäuse mit zwei Seitenmodulen, das nicht zu den STL-Dateien in `stl_gn1_6*` passt.
