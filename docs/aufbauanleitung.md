**Deutsch** · [English](assembly-guide.md)

# Aufbauanleitung: ein Garten GN 1/6

Diese Anleitung führt dich vom Bestellen bis zur ersten Pflanze. Du brauchst kein Vorwissen und musst nichts
löten. Alles wird gesteckt, geschraubt oder in Schraubklemmen geklemmt. Für die große Version mit 8 Pflanzen
und Pumpe steht, was anders ist, unter [Große Version: GN 1/2 mit Pumpe](grosse-version.md).

![Gesamtansicht GN 1/6](../3d-druck/ansicht_gn1_6.jpg)

> **Ehrlicher Stand (Dezember 2026):** Der Garten ist noch in früher Entwicklung. Bisher wurde noch
> keiner komplett an echter Hardware aufgebaut. Die Firmware ist noch nicht für den ESP32 kompiliert,
> die App gibt es noch nicht im App Store oder bei Google Play, und zwei Maße sind noch nicht nachgemessen
> (die Behältermaße unter dem Rand und die Lage der USB-C-Buchse am XIAO). Wenn du jetzt nachbaust, bist
> du einer der ersten. Was nicht passt, bitte als Issue im Repository melden.

Lite-Variante mit fertigem Relaisboard statt Steuerplatine: eigene Anleitung in [lite.md](lite.md).

## Überblick

| Schritt | Was | Dauer |
|---|---|---|
| 1 | [Teile bestellen](#1-teile-bestellen) | ca. 30 min, Lieferung 1 bis 3 Wochen |
| 2 | [Teile drucken](#2-teile-drucken) | ca. 25 bis 35 h Druckzeit, nebenbei |
| 3 | [Behälter und Rahmen prüfen](#3-behälter-und-rahmen-prüfen) | 10 min |
| 4 | [Gehäuse zusammenbauen](#4-gehäuse-zusammenbauen) | 30 min |
| 5 | [Lampenbogen bauen](#5-lampenbogen-bauen) | 30 min |
| 6 | [Steuerplatine einbauen und anschließen](#6-steuerplatine-einbauen-und-anschließen) | 45 min |
| 7 | [Firmware aufspielen](#7-firmware-aufspielen) | 30 min beim ersten Mal |
| 8 | [Erster Start und App](#8-erster-start-und-app) | 15 min |
| 9 | [Wassertest](#9-wassertest) | 1 Tag warten |
| 10 | [Die erste Pflanze](#10-die-erste-pflanze) | 15 min, dann 7 Tage Kresse |

Hilfe bei Problemen: [Wenn etwas nicht klappt](#wenn-etwas-nicht-klappt).

### Was du an Werkzeug brauchst

- Kreuzschlitz- oder Innensechskant-Schraubendreher für M3 (je nach Schrauben)
- kleiner Schlitzschraubendreher (2 bis 2,5 mm) für die Schraubklemmen
- kleine Zange oder Abisolierzange, falls Kabelenden noch nicht abisoliert sind
- Metallsäge oder Puk-Säge für das Alu-Profil
- Messbecher (1 l) und eine 5-ml-Spritze ohne Nadel
- Computer mit USB-C-Kabel (für die Firmware), Handy mit Bluetooth (für die App)
- Zugang zu einem 3D-Drucker mit mindestens 220 × 220 mm Bett, der PETG kann

## 1. Teile bestellen

Alles steht mit Mengen, Preisen und Links in der [Einkaufsliste](einkaufsliste.md). Ein Garten kostet
alles neu gekauft etwa 85 bis 145 €, ein großer Teil davon ist Verbrauchsmaterial wie Filament und Dünger.

Bestelle in dieser Reihenfolge, weil die Lieferzeiten sehr unterschiedlich sind:

1. **Steuerplatine bei JLCPCB** (ca. 2 Wochen). Die Bestelldateien liegen fertig in
   [`hardware/platine/fertigung/`](../hardware/platine/fertigung/), die Klick-für-Klick-Anleitung steht in
   [`hardware/platine/README.md`](../hardware/platine/README.md#bestellen-bei-jlcpcb). JLCPCB fertigt
   mindestens 5 Platinen. Wenn du Mitbauer findest, wird es für alle billiger.
2. **Teile von AliExpress** (1 bis 3 Wochen), falls du dort bestellst: Sensoren, Schwimmer, LED-Leiste,
   Alu-Profil.
3. **Teile von Amazon oder aus dem Laden** (1 bis 2 Tage): Behälter, Netzteil, Quelltöpfe, Dünger,
   Saatgut, Schrauben, Filament.

Auf drei Dinge besonders achten:

- **XIAO ESP32C3 in der Version „Pre-Soldered“** (mit eingelöteten Stiftleisten, Seeed 102010633).
  Die Version ohne Stiftleisten müsste man löten.
- **LED-Leiste für DC 12 V** mit schon angelötetem Kabel. Leisten für 24 V oder mit eigenem Treiber passen
  nicht. Das Kabel sollte mindestens 60 cm lang sein, weil es durch den ganzen Lampenbogen läuft
  (zu kurz? siehe [Schritt 5](#5-lampenbogen-bauen)).
- **Qwiic-Kabel 500 mm** für den Luftsensor. Der Sensor sitzt im rechten Seitenmodul, die Platine im
  linken, dazwischen liegt der ganze Behälter.

## 2. Teile drucken

Die fertigen Druckdateien liegen in [`3d-druck/stl_gn1_6/`](../3d-druck/stl_gn1_6/) (Stil Apple). Für die Stile Braun und Riffel gibt es eigene Ordner, siehe [Drei Stile](../3d-druck/README.md#drei-stile-zur-wahl); die Tabelle unten gilt für Apple und Braun (Braun dazu 1 × `dot` in Orange). Für die [Lite-Variante](lite.md#drucken) ersetzen Teile mit der Endung `_lite` die normalen. Alle Teile passen auf
ein 220-mm-Bett und drucken ohne Stützen.

| Datei | Anzahl | So aufs Bett legen |
|---|---|---|
| `frame.stl` | 1 | stehend, wie in der Datei |
| `lid.stl` | 1 | Oberseite nach unten (so liegt die Datei schon) |
| `lid_cover.stl` | 1 | Blende über der Technik, Oberseite nach unten (so liegt die Datei schon) |
| `side_module.stl` | 1 | linkes Modul mit Platine, auf der Innenseite liegend |
| `side_module_lite.stl` | 1 | rechtes Modul, ohne USB-Fenster |
| `module_cover.stl` | 1 | linker Außendeckel, Sichtseite aufs Bett, Rastzungen nach oben |
| `module_cover_blind_lite.stl` | 1 | rechter Außendeckel, ohne Loch fürs Netzteil |
| `post.stl` | 2 | liegend, flache Rückseite aufs Bett, diagonal |
| `post_spacer.stl` | 2 bis 4 | Distanzringe für die Höhe, wie in der Datei |
| `bend.stl` | 2 | flach |
| `bar.stl` | 1 | liegend, flache Rückseite aufs Bett |
| `plug.stl` | 4 | wie in der Datei; oder die passende Stufe aus dem Passtest (siehe unten) |
| `led_carrier.stl` | 1 | Lampenhaube, wie in der Datei (Apple: Öffnung nach unten, Braun und Riffel: Öffnung nach oben) |
| `plug_fill.stl` | 1 | wie in der Datei |
| `net_pot.stl` | 2 | Boden aufs Bett |
| `plug_pot.stl` | nach Bedarf | für ein leeres Pflanzloch |
| `post_ext.stl` | 0 oder 2 | nur für hohe Pflanzen, dann 2 `plug` mehr |

**Material:** PETG oder ASA, kein PLA. PLA wird durch Feuchtigkeit, Wärme der Lampe und Licht mit der
Zeit weich und spröde.

**Einstellungen:** 3 Wände, 20 % Füllung (Gyroid), 0,2 mm Schichthöhe. Deckel, Blende und Stopfen in einer dunklen,
lichtdichten Farbe drucken (am besten Schwarz). Fällt Licht ins Wasser, wachsen Algen.

**Passtest für den Lampenbogen:** Drucker und Filament fallen unterschiedlich aus. Darum vor dem Bogen
den kleinen Passtest aus `passtest/` im STL-Ordner deines Stils drucken: `fit_test.stl` (zwei kurze
Profilstücke) und die drei Steckverbinder `plug_spiel_02`, `_03` und `_04`. Die Kerben an der Seite sagen die
Stufe: 2 Kerben = 0,2 mm Spiel, 3 = 0,3 mm, 4 = 0,4 mm. Jeden Steckverbinder in beide Stücke stecken. Der
richtige geht nur in einer Lage hinein, gleitet mit etwas Druck, klickt an beiden Enden und lässt sich von
Hand nicht herausziehen. Von dieser Stufe dann 4 Stück (bei `post_ext` 6) statt `plug.stl` drucken.
`plug.stl` entspricht 0,3 mm (Riffel: 0,2 mm). Bei Marcels PETG passten 0,2 und 0,3 mm gut.

**Tipp:** Drucke zuerst den Rahmen und prüfe ihn mit dem Behälter (Schritt 3), bevor du den Rest
druckst. Die Maße unter dem Behälterrand sind geschätzt.

## 3. Behälter und Rahmen prüfen

1. Den leeren Behälter von oben in den Rahmen setzen. Er soll mit seinem umgebogenen Rand rundum auf der
   Auflage im Rahmen hängen, wie ein Topf in einem Wasserbad. Unter dem Behälterboden bleibt etwas Luft.
2. Der Behälter darf nicht klemmen und nicht wackeln. Mit den Griffmulden an den langen Seiten muss er
   sich leicht herausheben lassen.
3. Den Deckel auflegen. Er liegt auf dem Behälterrand und schließt oben bündig mit dem Rahmen ab. Vier kurze
   Stege an der Unterseite halten ihn in der Mitte. Rundum bleibt ein schmaler Streifen vom Edelstahlrand
   sichtbar, das ist gewollt. Der Deckel muss flach aufliegen, sonst kommt Licht ins Wasser.

Passt es nicht, bitte nicht nacharbeiten, sondern den Behälter nachmessen und die Maße als Issue melden
(oder selbst oben in [`3d-druck/smart_garden.scad`](../3d-druck/smart_garden.scad) eintragen und neu
exportieren, siehe [`3d-druck/README.md`](../3d-druck/README.md#anpassen-und-neu-exportieren)).
Am wichtigsten sind die Außenmaße des Rands und die Breite des Behälters direkt unter dem Rand.

## 4. Gehäuse zusammenbauen

![Seitenmodul mit Steuerplatine](../3d-druck/modul_gn1_6.png)

1. **Seitenmodule anschrauben.** Links und rechts je ein Seitenmodul mit 4 × M3 × 10 und Mutter an den
   Rahmen schrauben. **Vorne ist die Seite, an der später die Pflanzen stehen.** Von dort gesehen kommt
   links `side_module` hin (mit Platine, die USB-C-Öffnung zeigt nach hinten) und rechts `side_module_lite`
   (mit Luftsensor, ohne Öffnung). Alle Angaben zu links und rechts gelten ab hier von vorne gesehen.
   Die Kabelkerben im Rahmen liegen hinten.
2. Die Kabelkerben in Rahmen und Modulen liegen übereinander. Durch sie laufen später die Kabel unter der
   Blende in die Module.
3. Die Außendeckel (`module_cover`) noch nicht aufsetzen.
4. Vier Gummifüße (ca. 12 mm breit, 4 mm hoch) unter die Ecken des Rahmens kleben. Der Garten ist mit
   Lampenbogen knapp 40 cm hoch und steht dann sicherer.
5. Braun: den orangen `dot` vorne ins rechte Modul drücken.

## 5. Lampenbogen bauen

Der Bogen ist hohl. Das Kabel der LED-Leiste läuft innen durch Bogen und Pfosten nach unten ins linke
Seitenmodul. Darum das Kabel beim Zusammenstecken mit einfädeln.

1. **Alu-Profil kürzen:** mit der Säge auf 150 mm, Grat mit einer Feile oder Schleifpapier entfernen.
2. **LED-Leiste einkleben:** die Schutzfolie vom Klebeband der Leiste abziehen und die Leiste in das
   Alu-Profil kleben. Diffusor (die milchige Abdeckung) einclipsen.
3. **Bogen zusammenstecken:** Pfosten, Steckverbinder (`plug`), Bogenecken und Querträger zusammenstecken,
   bis es klickt. Die flache Seite des Profils ist hinten; dort rasten die Nasen der Steckverbinder in die
   Löcher. Falsch herum geht es nicht: Innen im Profil sitzt auf der Seite zur Bogenmitte eine kleine Rippe,
   der Steckverbinder hat die passende Nut. Hinten zeigt an jedem Ende eine kurze Rille, wo diese Seite ist.
   Richtig gesteckt laufen die Rillen über die Fuge durch und liegen alle zur Bogenmitte, so wie die
   Markierungen an Zeltstangen. Die beiden Pfosten sind gleich, der linke wird einfach umgedreht. Geht ein
   Steckverbinder nicht hinein, das Teil drehen statt drücken. Er sitzt anfangs stramm, weil sich feine
   Rippen an den Seiten zusammendrücken; das ist gewollt. Schrauben braucht es nicht. Zum Lösen die Nase
   mit einem Zahnstocher durch das Loch drücken.
4. **Lampenhaube** (`led_carrier`): zuerst das LED-Kabel von unten durch das 8-mm-Loch am linken Ende der Haube
   fädeln und das Profil daran hängen lassen. Dann die Haube mit 2 × M3 × 8 Senkkopf von unten unter den Querträger schrauben,
   Öffnung nach unten. Das geht nur, solange das Alu-Profil noch nicht drin ist: Die Schraubenköpfe liegen
   versenkt in der Haube, darüber kommt später das Profil.
5. **Kabel einfädeln:** Das Kabel gleich weiter durch das Loch direkt über der Haube unten in der linken
   Bogenecke (`bend`) stecken, dann durch die Bogenecke, den Steckverbinder und den linken Pfosten (`post`)
   nach unten schieben. Geht es schwer, zuerst einen steifen Draht oder Kabelbinder von unten durch den Pfosten
   schieben und das Kabel damit durchziehen.
6. **Profil einsetzen:** das Alu-Profil mit der LED-Leiste in die Haube drücken, bis die Rastnasen halten,
   Licht nach unten. Das übrige Kabel liegt in der Kammer am Ende der Haube.
7. **Höhe wählen:** Es gibt 3 Höhenstufen. Für den Start die unterste nehmen, also ohne Distanzring
   (die App sagt, wann es höher gehen soll). Für die nächste Stufe vor dem Aufsetzen je Hülse einen
   Distanzring (`post_spacer`) hineinfallen lassen, für die höchste zwei. Beide Seiten gleich.
8. **Bogen aufsetzen:** Die Pfosten von oben in die Steckhülsen der Seitenmodule stecken, flache Seite nach
   hinten. Der Pfosten mit dem LED-Kabel kommt ins linke Modul, das Kabel läuft durch die Ringe und unten
   aus der Hülse ins Modul. Zum Verstellen den Bogen wieder herausziehen.

**Kabel zu kurz?** Kein Löten nötig: mit einer Verbindungsklemme (z. B. WAGO 221-412) und einem Stück
zweiadrigem Kabel (0,5 mm²) im Seitenmodul verlängern. Farben merken: Rot bleibt Rot (Plus), Schwarz
bleibt Schwarz (Minus).

## 6. Steuerplatine einbauen und anschließen

![Steuerplatine von oben](../hardware/platine/vorschau.png)

Auf dem Bild oben und auf der Platine selbst ist jeder Anschluss beschriftet (J1, J3 usw.). Unten liegen
die Netzteilbuchse J1 und die Schraubklemmen J3, J4, J6 sowie die kleine Qwiic-Buchse J7. Rechts sitzt die
dreipolige Klemme J5. „Links“ und „rechts“ meinen hier immer die Platine so gedreht wie auf dem Bild.

### Platine einbauen

1. Den **XIAO ESP32C3** in die beiden Buchsenleisten stecken. Die USB-C-Buchse zeigt zur linken Kante,
   so wie auf der Platine aufgedruckt („<- USB-C“). Alle Stifte müssen in den Buchsen stecken, keiner
   daneben.
2. Die kleine Klebeantenne des XIAO auf den U.FL-Stecker am XIAO drücken (leise Klick). Die Antenne
   selbst klebst du später innen an den Außendeckel, nicht an Metall.
3. Die Platine mit 4 × M3 × 8 auf die Abstandshalter im linken Seitenmodul schrauben. Die
   USB-C-Buchse liegt dann an der Öffnung in der hinteren Wand, die Netzteilbuchse zeigt zum Außendeckel.

### Schraubklemmen benutzen

Mit dem kleinen Schlitzschraubendreher die Schraube oben auf der Klemme aufdrehen, das abisolierte
Kabelende (ca. 5 mm blankes Kupfer, Litzen verdrillt) ganz hineinstecken und die Schraube wieder
festdrehen. Danach **leicht am Kabel ziehen**: Es darf nicht herausrutschen. Kein blankes Kupfer darf aus
der Klemme schauen.

### Sensoren in den Deckel

![Deckel, Pflanzkörbe, Sensoren und Blende](../3d-druck/deckel_gn1_6.jpg)

1. **Schwimmerschalter:** Die M10-Mutter des Schwimmers in den Sechskant unten im Halter `float_stalk`
   drücken. Das Kabel von unten durch den Halter fädeln und den Schwimmer in die Mutter drehen (den ganzen
   Schwimmer drehen, ein paar Umdrehungen reichen). Den Halter von oben in das 25-mm-Loch im Deckel
   stecken, der Kragen liegt oben auf. So hängt der Schwimmer tief im Behälter und meldet „leer“ erst bei
   ca. 2 cm Restwasser, nicht schon, wenn der Pegel wie bei Kratky gewollt unter die Pflanzkörbe sinkt.
2. **Wassertemperaturfühler (DS18B20):** die Edelstahlhülse von oben durch das 7-mm-Loch schieben, so weit,
   dass die Spitze bei vollem Behälter im Wasser hängt, aber den Boden nicht berührt.
3. Beide Kabel oben auf dem Deckel nach links legen und durch die Kabelkerbe ins linke Modul führen.
4. Die Blende (`lid_cover`) kommt erst drauf, wenn alles angeschlossen ist und läuft (Schritt 8).

### Anschließen

| Was | Klemme | Wie |
|---|---|---|
| LED-Leiste | **J3** (unten, zweite von links) | links Rot (+12 V), rechts Schwarz (−). Hier auf die Farben achten, sonst bleibt die LED dunkel |
| Schwimmer | **J6** (unten, vierte von links) | beide Adern, egal welche wohin |
| DS18B20 | **J5** (rechte Kante, 3 Pole) | von unten nach oben: Rot (3,3 V), Gelb oder Weiß (Daten), Schwarz (GND). Die Farben stehen meist im Angebot; im Zweifel dort nachsehen |
| Luftsensor SHT40 | **J7** (Qwiic, unten rechts) | Qwiic-Kabel einstecken, passt nur in einer Richtung |
| Reserve | J4 | bleibt leer (bei der [großen Version](grosse-version.md) kommt hier die Pumpe dran) |

**Luftsensor:** Den SHT40 im rechten Seitenmodul mit einem doppelseitigen Klebepad innen hinter das
Lochraster (die Lüftung) oben im Außendeckel kleben. Dort misst er die Raumluft und nicht die Wärme der Lampe. Das
Qwiic-Kabel läuft durch die rechte Kabelkerbe, hinten oben über den Deckel und durch die linke Kerbe zur
Platine. Später liegt es unsichtbar unter der Blende.

**Netzteil noch nicht einstecken.** Erst kommt die Firmware.

## 7. Firmware aufspielen

Das musst du nur einmal machen. Danach kommen Einstellungen über die App.

> **Stand:** Die Firmware ist noch nicht für den ESP32 kompiliert worden. Wenn beim Bauen Fehler kommen,
> bitte die Meldung als Issue melden.

1. **Visual Studio Code** installieren (kostenlos, [code.visualstudio.com](https://code.visualstudio.com/)).
2. In VS Code links auf „Extensions“ klicken, nach **PlatformIO IDE** suchen und installieren. Das dauert
   beim ersten Mal ein paar Minuten.
3. Das Repository herunterladen: auf GitHub „Code“ → „Download ZIP“, entpacken.
4. In VS Code „File“ → „Open Folder…“ und den Ordner `firmware` öffnen (nicht den ganzen Repository-Ordner).
5. Den XIAO per **USB-C-Kabel** mit dem Computer verbinden. Das Netzteil muss dafür nicht stecken. Manche
   USB-C-Kabel laden nur und übertragen keine Daten; dann ein anderes nehmen.
6. Unten in der blauen Leiste die Umgebung **`env:gn16`** auswählen und auf den Pfeil (**Upload**)
   klicken.
7. Fertig ist es, wenn im Terminal `SUCCESS` steht.

Klappt der Upload nicht: den Taster **BOOT** am XIAO gedrückt halten, kurz **RESET** drücken, BOOT
loslassen und den Upload noch einmal starten.

Wer lieber die Kommandozeile nimmt: siehe [`firmware/README.md`](../firmware/README.md#bauen-und-flashen).

## 8. Erster Start und App

1. **Netzteil einstecken** (12 V in die Buchse J1). Die grüne Status-LED auf der Platine leuchtet oder
   blinkt.
2. **App installieren.** Die App gibt es noch nicht im App Store oder bei Google Play. Bis dahin muss man
   sie selbst bauen, siehe [`app/README.md`](../app/README.md#bauen). Ohne Garten kannst du sie mit dem
   eingebauten Demo-Garten ausprobieren.
3. **Koppeln:** Bluetooth am Handy einschalten, die App öffnen und nach Gärten suchen. Der Garten heißt
   `SmartGarden-XXXX`. In den ersten 5 Minuten nach dem Einstecken darf sich ein neues Handy koppeln,
   solange noch keins gekoppelt ist. Später (zum Beispiel für ein zweites Handy) den Außendeckel abnehmen
   und den Taster **BOOT** am XIAO 3 Sekunden drücken. Die Status-LED blinkt dann schnell, und für
   2 Minuten ist Koppeln möglich.
4. Beim Verbinden stellt die App Uhrzeit und Zeitzone am Garten. Danach zeigt sie Luft, Luftfeuchte,
   Wassertemperatur und Wasserstand.
5. **Lampe testen:** In der App das Licht einschalten. Oder am Gerät kurz auf BOOT drücken.
6. **Antenne aufkleben und schließen:** Die Klebeantenne innen an den linken Außendeckel kleben, weg vom
   Edelstahl. Beide Außendeckel eindrücken, bis die vier Rastzungen einrasten (zum Öffnen unten an der Fingermulde ziehen). 
7. **Blende aufsetzen:** Kabel flach auf den Deckel legen und die Blende hinten auf den Deckel drücken. Ihr
   Einfüllrohr steckt im großen Loch, der kleine Zapfen im kleinen. Die schrägen Enden decken die Kabelkerben ab.
   Kein Kabel einklemmen. Dann den Stopfen (`plug_fill`) einsetzen.

## 9. Wassertest

Bevor eine Pflanze einzieht, einmal mit klarem Wasser testen.

1. Den Stopfen abnehmen und langsam 1 l Leitungswasser durch das Einfüllrohr gießen.
2. In der App muss der Wasserstand jetzt **„ok“** zeigen und die Wassertemperatur einen sinnvollen Wert
   (Raumtemperatur, etwa 18 bis 24 °C).
3. Wasser mit dem Messbecher wieder abschöpfen, bis nur noch ein kleiner Rest im Behälter ist. Jetzt muss
   die App **„nachfüllen“** melden und die Status-LED langsam blinken.
4. **Zeigt die App genau andersherum** („nachfüllen“ bei vollem Behälter)? Dann ist der Schwimmer
   verkehrt herum. Bei vielen dieser Schwimmerschalter kann man den Sicherungsring unten abziehen, den
   Schwimmer umgedreht wieder aufstecken und den Ring wieder aufsetzen. Geht das nicht, in
   `firmware/include/pins.h` `FLOAT_EMPTY_LEVEL` auf `HIGH` setzen und die Firmware neu aufspielen.
5. Einen Tag stehen lassen und prüfen, dass nichts tropft und der Rahmen trocken bleibt.

## 10. Die erste Pflanze

Ab hier übernimmt die App. Sie führt dich Schritt für Schritt durch den Starttag und sagt dir danach jeden
Tag, was zu tun ist.

- **Fang mit Kresse an.** Der Plan „Kresse (Testlauf)“ dauert nur 7 Tage. So siehst du schnell, ob Licht,
  Wasser und Sensoren funktionieren, bevor du Basilikum oder Salat säst.
- In der App die Dosis von der Düngerflasche einmal eintragen (Milliliter pro Liter). Danach rechnet die App
  jede Düngermenge selbst aus. Zum Abmessen die 5-ml-Spritze nehmen.
- Der Ablauf am Starttag in Kürze: Kokos-Quelltöpfe in Wasser quellen lassen, in die gedruckten
  Pflanzkörbe setzen, säen, Behälter mit etwa 1,1 l Nährlösung füllen, Körbe in den Deckel setzen. Der
  Quelltopf steht unten im Wasser.
- Danach **nicht nachfüllen, bis die App es sagt.** Der Garten arbeitet nach dem Kratky-Prinzip: Der
  Wasserstand sinkt mit der Zeit, und die Wurzeln wachsen dem Wasser hinterher. In der Luft zwischen Wasser
  und Deckel atmen sie.
- Leere Pflanzlöcher mit `plug_pot` verschließen, damit kein Licht ins Wasser fällt.

![Pflanzkorb für Kokos-Quelltöpfe](../3d-druck/pflanzkorb.png)

## Wenn etwas nicht klappt

| Problem | Mögliche Ursache und Lösung |
|---|---|
| Status-LED bleibt dunkel | Netzteil steckt nicht richtig oder liefert nicht 12 V. Der XIAO sitzt nicht richtig in den Buchsenleisten |
| Lampe bleibt aus, solange nur USB-C steckt | Das ist normal: Über USB-C läuft nur der XIAO, die Lampe braucht das 12-V-Netzteil |
| Lampe bleibt dunkel | Rot und Schwarz an J3 vertauscht. Die Leiste ist keine 12-V-Leiste. Kabel lose in der Klemme (leicht ziehen) |
| Lampe flackert | Netzteil zu schwach (mindestens 1,5 A) oder Wackelkontakt in der Klemme |
| App findet den Garten nicht | Bluetooth und Standortfreigabe (Android) am Handy an? Netzteil steckt? Antenne am XIAO aufgesteckt? |
| Koppeln schlägt fehl | Kopplungsmodus ist vorbei: BOOT 3 s drücken, dann innerhalb von 2 min neu verbinden |
| Wassertemperatur fehlt | Adern an J5 vertauscht oder lose. Reihenfolge von unten: 3,3 V, Daten, GND |
| Luftwerte fehlen | Qwiic-Stecker nicht ganz drin. Bei manchen Nachbau-Sensoren ist die Buchse falsch belegt: anderen Sensor probieren |
| Wasserstand immer falsch herum | Schwimmer umdrehen, siehe [Schritt 9](#9-wassertest) |
| Grüne Beläge im Wasser | Licht fällt ins Wasser: dunklen Deckel verwenden, leere Löcher mit `plug_pot` schließen, Nachfüllport mit `plug_fill` verschließen |
| Upload der Firmware klappt nicht | Anderes USB-C-Kabel (Datenkabel). BOOT halten, RESET drücken, BOOT loslassen, erneut hochladen |
| Alles zurücksetzen | BOOT 10 Sekunden drücken: Werkseinstellungen, alle Kopplungen gelöscht, Neustart |

Hängst du fest? Bitte ein Issue im Repository aufmachen, mit Foto und dem, was die App anzeigt.

## Mehr dazu

- [Einkaufsliste](einkaufsliste.md)
- [3D-Druck: Maße, Teile, Anpassen](../3d-druck/README.md)
- [Hardware](../hardware/README.md) und [Steuerplatine](../hardware/platine/README.md)
- [Firmware](../firmware/README.md), [App](../app/README.md)
