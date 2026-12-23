**Deutsch** · [English](assembly-guide.md)

# Aufbauanleitung: ein Garten GN 1/6

Diese Anleitung führt dich vom Bestellen bis zur ersten Pflanze. Du brauchst kein Vorwissen und musst nichts
löten. Alles wird gesteckt, geschraubt oder in Schraubklemmen geklemmt. Für die große Version mit 8 Pflanzen
und Pumpe steht, was anders ist, unter [Große Version: GN 1/2 mit Pumpe](grosse-version.md).

![Gesamtansicht GN 1/6](../3d-druck/ansicht_gn1_6.jpg)

> **Ehrlicher Stand (Dezember 2026):** Der Garten ist noch in früher Entwicklung. Bisher wurde noch
> keiner komplett an echter Hardware aufgebaut. Die Firmware ist noch nicht für den ESP32 kompiliert,
> die App gibt es noch nicht im App Store oder bei Google Play, das Gehäuse ist neu konstruiert und
> noch nicht gedruckt, und zwei Maße sind noch nicht nachgemessen
> (die Behältermaße unter dem Rand und die Lage der USB-C-Buchse am XIAO). Wenn du jetzt nachbaust, bist
> du einer der ersten. Was nicht passt, bitte als Issue im Repository melden.

Lite-Variante mit fertigem Relaisboard statt Steuerplatine: eigene Anleitung in [lite.md](lite.md).

## Überblick

| Schritt | Was | Dauer |
|---|---|---|
| 1 | [Teile bestellen](#1-teile-bestellen) | ca. 30 min, Lieferung 1 bis 3 Wochen |
| 2 | [Teile drucken](#2-teile-drucken) | ca. 25 bis 35 h Druckzeit, nebenbei |
| 3 | [Behälter und Gehäuse prüfen](#3-behälter-und-gehäuse-prüfen) | 10 min |
| 4 | [Gehäuse vorbereiten](#4-gehäuse-vorbereiten) | 15 min |
| 5 | [Lampe bauen](#5-lampe-bauen) | 45 min |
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
- Metallsäge oder Puk-Säge für die Alu-Profile
- Messbecher (1 l) und eine 5-ml-Spritze ohne Nadel
- Computer mit USB-C-Kabel (für die Firmware), Handy mit Bluetooth (für die App)
- Zugang zu einem 3D-Drucker mit mindestens 220 × 220 mm Bett, der PETG kann

## 1. Teile bestellen

Alles steht mit Mengen, Preisen und Links in der [Einkaufsliste](einkaufsliste.md). Ein Garten kostet
alles neu gekauft etwa 90 bis 155 €, ein großer Teil davon ist Verbrauchsmaterial wie Filament und Dünger.

Bestelle in dieser Reihenfolge, weil die Lieferzeiten sehr unterschiedlich sind:

1. **Steuerplatine bei JLCPCB** (ca. 2 Wochen). Die Bestelldateien liegen fertig in
   [`hardware/platine/fertigung/`](../hardware/platine/fertigung/), die Klick-für-Klick-Anleitung steht in
   [`hardware/platine/README.md`](../hardware/platine/README.md#bestellen-bei-jlcpcb). JLCPCB fertigt
   mindestens 5 Platinen. Wenn du Mitbauer findest, wird es für alle billiger.
2. **Teile von AliExpress** (1 bis 3 Wochen), falls du dort bestellst: Sensoren, Schwimmer, LED-Leisten,
   Alu-Profil.
3. **Teile von Amazon oder aus dem Laden** (1 bis 2 Tage): Behälter, Netzteil, Quelltöpfe, Dünger,
   Saatgut, Schrauben, Filament.

Auf zwei Dinge besonders achten:

- **XIAO ESP32C3 in der Version „Pre-Soldered“** (mit eingelöteten Stiftleisten, Seeed 102010633).
  Die Version ohne Stiftleisten müsste man löten.
- **Zwei gleiche LED-Leisten für DC 12 V** mit schon angelötetem Kabel. Leisten für 24 V oder mit eigenem Treiber passen
  nicht. Die Kabel sollten mindestens 60 cm lang und dünn sein, weil beide durch Lampenarm und Pfosten laufen
  (zu kurz oder zu dick? siehe [Schritt 5](#5-lampe-bauen)).

## 2. Teile drucken

Die fertigen Druckdateien liegen in [`3d-druck/stl_gn1_6/`](../3d-druck/stl_gn1_6/) (Stil Apple). Für Braun und Riffel gibt es eigene Ordner, siehe [Drei Stile](../3d-druck/README.md#drei-stile-zur-wahl). Die Tabelle gilt für alle drei. Für die [Lite-Variante](lite.md#drucken) werden einige Teile ausgetauscht. Alle Teile passen auf
ein 220-mm-Bett, liegen in der Datei schon richtig und drucken ohne Stützen.

| Datei | Anzahl | Hinweis |
|---|---|---|
| `housing.stl` | 1 | das Gehäuse, 202 × 210 mm. Mittig aufs Bett, für einen Rand (Brim) bleiben bei 220 mm nur 5 mm |
| `lid.stl` | 1 | Pflanzdeckel, 100 % Füllung |
| `lid_cover.stl` | 1 | Abdeckung über Deckel und Technikfach |
| `back_panel.stl` | 1 | Rückwand |
| `post.stl` | 2 | Pfosten, 4 Wände |
| `arm.stl` | 2 | Lampenarme, 4 Wände |
| `connector.stl` | 2 | Steckverbinder, 100 % Füllung. Erst nach dem Passtest (siehe unten) |
| `lamp_hood.stl` | 1 | Lampenhaube |
| `led_clamp.stl` | 3 | Klemmplatten für die LED-Profile, 100 % Füllung |
| `post_spacer_6.stl` | 2 | Distanzstücke für die unterste Lampenstufe |
| `post_spacer_26.stl`, `post_spacer_46.stl` | je 2 | für die mittlere und obere Stufe, kann man später drucken |
| `plug_fill.stl` | 1 | Stopfen |
| `float_stalk.stl` | 1 | Schwimmerhalter |
| `net_pot.stl` | 2 | Pflanzkörbe |
| `plug_pot.stl` | nach Bedarf | für ein leeres Pflanzloch |
| `dot.stl` | nur Braun: 1 | in Orange |

**Material:** PETG, ASA oder ABS, kein PLA. PLA wird durch Feuchtigkeit, Wärme der Lampe und Licht mit der
Zeit weich und spröde.

**Einstellungen:** 3 Wände, 15 % Füllung (Gyroid), 0,2 mm Schichthöhe, wo oben nichts anderes steht. Deckel, Abdeckung und Stopfen in einer dunklen,
lichtdichten Farbe drucken (am besten Schwarz). Fällt Licht ins Wasser, wachsen Algen.

**Passtest für die Lampe:** Drucker und Filament fallen unterschiedlich aus. Darum zuerst einen
`connector.stl` und ein `post_spacer_26.stl` drucken. Beide haben dasselbe Profil wie Pfosten und Arm. Die Rippe innen im
Distanzstück muss in die Nut des Steckverbinders zeigen, anders passt er nicht hinein. Der
Steckverbinder soll sich mit leichtem Druck in das Distanzstück schieben lassen und nicht wackeln. Klemmt er,
`passtest/connector_play_03.stl` nehmen (0,3 mm Spiel je Seite), wackelt er, `passtest/connector_play_01.stl` (0,1 mm).
`connector.stl` hat 0,2 mm. Das Distanzstück soll außerdem ohne Kraft in die Aufnahme im Gehäuse gleiten.

**Tipp:** Drucke danach das Gehäuse und prüfe es mit dem Behälter (Schritt 3), bevor du den Rest
druckst. Die Maße unter dem Behälterrand sind geschätzt. Noch besser: Behälter vorher nachmessen und mit
[diesen Werten](../3d-druck/README.md#annahmen-bitte-prüfen) vergleichen.

## 3. Behälter und Gehäuse prüfen

1. Den leeren Behälter von oben in das Gehäuse setzen. Er soll mit seinem umgebogenen Rand rundum auf der
   Auflage hängen, wie ein Topf in einem Wasserbad. Unter dem Behälterboden bleibt etwas Luft.
2. Der Behälter darf nicht klemmen und nicht wackeln. An den Mulden oben links und rechts muss er
   sich leicht herausheben lassen.
3. Den Deckel auflegen. Er liegt auf dem Behälterrand und schließt oben bündig mit dem Gehäuse ab. Vier kurze
   Stege an der Unterseite halten ihn in der Mitte. Rundum bleibt ein schmaler Streifen vom Edelstahlrand
   sichtbar, das ist gewollt. Der Deckel muss flach aufliegen, sonst kommt Licht ins Wasser.

Passt es nicht, bitte nicht nacharbeiten, sondern den Behälter nachmessen und die Maße als Issue melden
(oder selbst anpassen, siehe [`3d-druck/quelle_gn1_6/`](../3d-druck/quelle_gn1_6/README.md)).
Am wichtigsten sind die Außenmaße des Rands und die Breite des Behälters direkt unter dem Rand.

## 4. Gehäuse vorbereiten

**Vorne ist die Seite, an der später die Pflanzen stehen,** hinten ist das offene Technikfach. Alle Angaben zu
links und rechts gelten ab hier von vorne gesehen.

1. Vier Gummifüße (ca. 12 mm breit, 4 mm hoch) in die flachen Mulden unter dem Gehäuse kleben. Sie gehören
   fest dazu, der Garten ist mit Lampe knapp 40 cm hoch.
2. Probeweise die Rückwand (`back_panel`) von oben in die beiden Nuten hinten schieben, bis sie unten steht. Die offene Kerbe
   für das Netzteilkabel zeigt nach unten. Sie soll ohne Kraft gleiten. Danach wieder herausziehen.
3. Braun: den orangen `dot` mit einem kleinen Tropfen Kleber vorne in die runde Mulde setzen.
4. Den Garten immer unten an den Griffmulden links und rechts tragen, nie an der Lampe.

## 5. Lampe bauen

![Lampe von unten mit zwei LED-Leisten](../3d-druck/lampe_gn1_6.jpg)

Die Lampe hat zwei LED-Leisten nebeneinander. Ihre Kabel laufen innen durch den **rechten** Arm und den
rechten Pfosten nach unten ins Technikfach. Darum die Kabel beim Zusammenstecken mit einfädeln.

1. **Alu-Profile kürzen:** mit der Säge zwei Stücke auf 150 mm, Grat mit einer Feile oder Schleifpapier entfernen.
2. **LED-Leisten einkleben:** die Schutzfolie vom Klebeband abziehen und je eine Leiste in ein
   Alu-Profil kleben. Beide Kabel sollen am selben Ende herauskommen. Diffusor (die milchige Abdeckung) einclipsen.
3. **Kabel in den rechten Arm:** Die Haube (`lamp_hood`) hat nur an einem Ende neben der Wanne eine kleine Kammer für die
   Kabel. Dieses Ende ist am fertigen Garten rechts. Beide Kabel aus der Wanne durch die Kammer in das Loch für den Arm
   schieben und weiter durch den rechten Arm (`arm`) fädeln. Geht es schwer, zuerst einen steifen Draht oder Kabelbinder
   durchschieben und die Kabel damit nachziehen.
4. **Arme in die Haube stecken**, bis sie anstoßen (36 mm tief), und von unten mit je 1 × **M3 × 8 Senkkopf** sichern.
   Keine längeren Schrauben nehmen, sie würden in den Kabelkanal ragen.
5. **Profile einsetzen:** beide Alu-Profile links und rechts der drei Stege in die Wanne legen, Licht nach
   unten. Je eine Klemmplatte (`led_clamp`) in die Tasche jedes Stegs setzen und mit 1 × **M3 × 8 Senkkopf** festschrauben, bis
   die Profile nicht mehr wackeln. Kein Kabel einklemmen.
6. **Pfosten anstecken:** Die Kabel durch den Steckverbinder (`connector`) und den rechten Pfosten (`post`)
   fädeln. Der Steckverbinder kommt zur Hälfte in den Arm, zur Hälfte in den Pfosten. Seine dicke Seite mit den
   zwei Schraublöchern zeigt nach hinten. Eine Rippe in Arm und Pfosten passt nur in die Nut des Steckverbinders:
   Geht er nicht hinein, umdrehen und nicht drücken. Hinten treffen sich an der Fuge zwei kurze Rillen. Beim Pfosten ist das Ende mit dem einzelnen versenkten Loch oben, die drei kleinen Löcher sind unten.
   Links genauso, nur ohne Kabel.
7. **Verschrauben:** von hinten je Seite 2 × M3 × 10 Senkkopf, eine in den Arm und eine in den Pfosten. Die Schrauben
   schneiden sich ihr Gewinde selbst: gerade ansetzen, langsam drehen und aufhören, sobald der Kopf anliegt.
8. **Höhe wählen:** Für den Start die unterste Stufe nehmen, also `post_spacer_6`
   (die App sagt, wann es höher gehen soll). In **jede** der beiden Aufnahmen hinten im Gehäuse kommt genau ein
   Distanzstück, auch auf der untersten Stufe. Beide Seiten gleich.
9. **Lampe aufsetzen:** Die Kabel durch das rechte Distanzstück und unten durch das Loch in der Aufnahme ins
   Technikfach ziehen, dann beide Pfosten in die Aufnahmen schieben, bis sie aufstehen.
10. **Sichern:** hinten am Gehäuse je Seite 1 × M3 × 10 Senkkopf in den Pfosten drehen. Die Spitze ragt innen etwa
    1 mm vor. Rechts darum die Kabel leicht straff halten und langsam drehen. Lässt sich ein Kabel danach nicht mehr
    bewegen, die Schraube wieder lösen und das Kabel zur Seite schieben.

**Höhe später ändern:** Netzteil ziehen, LED-Kabel an J3 lösen, die zwei Schrauben hinten am Gehäuse lösen, Lampe herausziehen,
Distanzstücke tauschen, alles wieder zusammensetzen.

**Kabel zu dick?** Durch den Steckverbinder passen beide zusammen nur, wenn sie in 5 × 6,5 mm Platz haben. Sonst
Leisten mit dünnerem Kabel nehmen.

**Kabel zu kurz?** Kein Löten nötig: mit Verbindungsklemmen (z. B. WAGO 221-412) und zweiadrigem Kabel (0,5 mm²) im
Technikfach verlängern. Farben merken: Rot bleibt Rot (Plus), Schwarz bleibt Schwarz (Minus).

**Wärme:** Zwei Leisten geben doppelt so viel Wärme ab wie eine. Die Löcher oben in der Haube nicht abdecken und in den
ersten Stunden bei vollem Licht ab und zu fühlen, ob die Haube heiß wird.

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
   selbst klebst du später innen an die Rückwand, nicht an Metall.
3. Den Garten von hinten anschauen und die Platine **aufrecht** mit 4 × M3 × 8 auf die vier Abstandshalter im
   Technikfach schrauben (von vorne gesehen links). Die USB-C-Buchse zeigt nach oben, die Netzteilbuchse J1 und die Schraubklemmen zeigen zur
   Mitte.

![Technikfach von hinten, ohne Rückwand und Abdeckung](../3d-druck/technikfach_gn1_6.jpg)

### Schraubklemmen benutzen

Mit dem kleinen Schlitzschraubendreher die Schraube oben auf der Klemme aufdrehen, das abisolierte
Kabelende (ca. 5 mm blankes Kupfer, Litzen verdrillt) ganz hineinstecken und die Schraube wieder
festdrehen. Danach **leicht am Kabel ziehen**: Es darf nicht herausrutschen. Kein blankes Kupfer darf aus
der Klemme schauen.

### Sensoren in den Deckel

![Deckel, Pflanzkörbe, Schwimmerhalter und Abdeckung](../3d-druck/deckel_gn1_6.jpg)

1. **Schwimmerschalter:** Die M10-Mutter des Schwimmers in den Sechskant unten im Halter `float_stalk`
   drücken. Das Kabel von unten durch den Halter fädeln und den Schwimmer in die Mutter drehen (den ganzen
   Schwimmer drehen, ein paar Umdrehungen reichen). Den Halter von oben in das 25-mm-Loch im Deckel
   stecken, der Kragen liegt oben auf. So hängt der Schwimmer tief im Behälter und meldet „leer“ erst bei
   ca. 2 cm Restwasser, nicht schon, wenn der Pegel wie bei Kratky gewollt unter die Pflanzkörbe sinkt.
2. **Wassertemperaturfühler (DS18B20):** die Edelstahlhülse von oben durch das 7-mm-Loch schieben, so weit,
   dass die Spitze bei vollem Behälter im Wasser hängt, aber den Boden nicht berührt.
3. Beide Kabel oben auf dem Deckel nach hinten legen und durch die breite Kerbe in der Mitte ins Technikfach führen.
4. Die Abdeckung (`lid_cover`) kommt erst drauf, wenn alles angeschlossen ist und läuft (Schritt 8).

### Anschließen

| Was | Klemme | Wie |
|---|---|---|
| beide LED-Leisten | **J3** (unten, zweite von links) | beide roten Adern links (+12 V), beide schwarzen rechts (−), je zwei Adern in eine Klemme. Passen sie nicht zusammen hinein: mit zwei WAGO 221-413 zusammenführen und je ein kurzes Stück Kabel zur Klemme. Auf die Farben achten, sonst bleibt die LED dunkel |
| Schwimmer | **J6** (unten, vierte von links) | beide Adern, egal welche wohin |
| DS18B20 | **J5** (rechte Kante, 3 Pole) | von unten nach oben: Rot (3,3 V), Gelb oder Weiß (Daten), Schwarz (GND). Die Farben stehen meist im Angebot; im Zweifel dort nachsehen |
| Luftsensor SHT40 | **J7** (Qwiic, unten rechts) | Qwiic-Kabel einstecken, passt nur in einer Richtung |
| Reserve | J4 | bleibt leer (bei der [großen Version](grosse-version.md) kommt hier die Pumpe dran) |

**Links und rechts bei den Klemmen** gelten für die Platine wie auf dem Bild oben. Eingebaut steht sie hochkant, die
Beschriftung auf der Platine hilft beim Zuordnen.

**Luftsensor:** Den SHT40 mit einem doppelseitigen Klebepad innen an die Rückwand kleben, hinter das untere
Lochraster auf der Seite **ohne** Platine. Dort zieht Raumluft herein. Das Qwiic-Kabel so lang lassen, dass man die
Rückwand herausziehen kann.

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
   solange noch keins gekoppelt ist. Später (zum Beispiel für ein zweites Handy) die Abdeckung abheben
   und den Taster **BOOT** am XIAO 3 Sekunden drücken. Die Status-LED blinkt dann schnell, und für
   2 Minuten ist Koppeln möglich.
4. Beim Verbinden stellt die App Uhrzeit und Zeitzone am Garten. Danach zeigt sie Luft, Luftfeuchte,
   Wassertemperatur und Wasserstand.
5. **Lampe testen:** In der App das Licht einschalten. Oder am Gerät kurz auf BOOT drücken.
6. **Antenne aufkleben und schließen:** Die Klebeantenne innen an die Rückwand kleben, weg vom
   Edelstahl. Das Netzteilkabel in die Kerbe unten legen und die Rückwand von oben in ihre Nuten schieben.
7. **Abdeckung aufsetzen:** Kabel flach auf den Deckel legen und die Abdeckung (`lid_cover`) aufsetzen. Ihr
   Einfüllrohr steckt im 30-mm-Loch im Deckel, zwei Laschen greifen hinten ins Technikfach. Sie hält auch die Rückwand fest.
   Kein Kabel einklemmen. Dann den Stopfen (`plug_fill`) einsetzen. Zum Öffnen erst die Abdeckung abheben, dann die Rückwand nach oben herausziehen.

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
5. Einen Tag stehen lassen und prüfen, dass nichts tropft und Gehäuse und Technikfach trocken bleiben.
6. **Standprobe:** Mit etwa 0,6 l Wasser vorsichtig oben gegen die Lampe drücken und den Garten dabei festhalten. In der
   Simulation kippten Apple und Braun ab etwa 500 g Dauerdruck. Mit Kindern oder Katzen im Haushalt den Garten an die Wand oder auf eine größere
   Platte stellen.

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
| Lampe bleibt dunkel | Rot und Schwarz an J3 vertauscht. Die Leisten sind keine 12-V-Leisten. Kabel lose in der Klemme (leicht ziehen) |
| Lampe flackert | Netzteil zu schwach (mindestens 1,5 A, besser 2 A) oder Wackelkontakt in der Klemme |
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
