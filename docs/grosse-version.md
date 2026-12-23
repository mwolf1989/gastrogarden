**Deutsch** · [English](large-version.md)

# Große Version: GN 1/2 mit Pumpe

Die große Version hat Platz für 8 Pflanzen statt 2. Eine kleine Pumpe tröpfelt tagsüber jede Stunde
Nährlösung auf jeden Pflanzkorb, darum darf der Wasserstand weit sinken, bevor man nachfüllen muss.
Steuerplatine, Sensoren, Firmware und App sind dieselben wie bei der kleinen Version. Das Gehäuse ist ein
Stecksystem ohne Schrauben und ohne Werkzeug, und jedes Teil passt auf ein 220 × 220 mm großes Druckbett.

![Gesamtansicht GN 1/2](../3d-druck/ansicht_gn1_2.png)

> **Ehrlicher Stand (Dezember 2026):** Die große Version gibt es bisher nur als Entwurf. Nichts davon ist
> gedruckt oder an echter Hardware getestet: weder das Stecksystem (Spiel der Steckverbindungen) noch die
> Pumpe, der Tropfverteiler oder die Füllmengen. Die Firmware-Variante `gn12` ist noch nicht für den ESP32
> kompiliert. Wer sie als Erster baut, druckt am besten zuerst ein Rahmenviertel-Paar zur Probe.

Für alles, was gleich ist wie bei der kleinen Version (Platine bestellen, Firmware aufspielen, App, erste
Pflanze), gilt die [Aufbauanleitung](aufbauanleitung.md). Hier steht nur, was anders ist.

## Klein und groß im Vergleich

| | GN 1/6 (klein) | GN 1/2 (groß) |
|---|---|---|
| Behälter | HENDI 806630, 100 mm tief, 1,6 l | GN 1/2, 150 mm tief, ca. 9,5 l |
| Pflanzen | 2 | 8 |
| Anbau | Kratky, ohne Pumpe | Tropfbewässerung mit Pumpe, Kratky als Rückfallebene |
| Licht | 2 gleiche LED-Leisten, zusammen ca. 12 W | 2 gleiche LED-Leisten, zusammen ca. 12 W |
| Netzteil | 12 V, 2 A (mind. 1,5 A) | 12 V, 2 A |
| Nachfüllen (grob geschätzt) | alle 1 bis 2 Wochen ca. 0,5 l | je nach Pflanzengröße alle 4 bis 14 Tage ca. 4 bis 5 l |
| Gehäuse | Gehäuse und Deckel je 1 Teil, Lampe verschraubt | Rahmen und Deckel je 4 Viertel, gesteckt, ohne Schrauben |
| Maße mit Lampe | ca. 202 × 210 × 375 mm | ca. 456 × 286 × 470 mm |
| Firmware | `pio run -e gn16` | `pio run -e gn12` |
| Kosten Technik und Behälter (Schätzung) | ca. 45 bis 85 € | ca. 70 bis 115 € |

## Wie die Pumpe arbeitet

Die Pumpe liegt am Boden des Behälters. Ein Schlauch führt durch die Mitte des Deckels in den gedruckten
Verteiler (`pump_hub`). Von dort gehen 8 dünne Schläuche (4/6 mm) zu den Pflanzkörben, je einer pro
Korb, und das Wasser tröpfelt auf den Kokos-Quelltopf. Was durchläuft, fällt zurück in den Behälter.

- **Plan:** alle 60 Minuten für 15 Sekunden, nur zwischen Licht an und Licht aus. Nachts ist Ruhe,
  damit nichts brummt. Ohne gestellte Uhrzeit pumpt sie trotzdem, damit nichts austrocknet.
- **Trockenlaufschutz:** Der Schwimmer hängt am Halter `float_stalk` tief im Behälter und meldet bei
  etwa 3 cm Restwasser „leer“. Dann schaltet die Firmware die Pumpe sofort ab, auch einen Handlauf.
- **Warum das hilft:** Bei Kratky muss der Wasserstand genau zum Wurzelstand passen. Mit der Pumpe bleibt
  der Quelltopf feucht, auch wenn der Pegel tief unter den Körben steht. Die App nennt trotzdem die
  Füllhöhe passend zur Phase; ohne Pumpe (zum Beispiel wenn sie ausfällt) läuft der Garten dann wie
  Kratky weiter.
- **Einstellen:** über die App-Schnittstelle oder Home Assistant, siehe
  [`firmware/docs/BLE.md`](../firmware/docs/BLE.md) (`pump.interval_min`, `pump.duration_s`, `pump.day_only`).

## Einkaufsliste: was anders ist

Alles aus der [Einkaufsliste der kleinen Version](einkaufsliste.md) gilt, mit diesen Änderungen.
Preise sind Schätzungen, Links sind Suchlinks (Amazon und AliExpress ließen sich nicht direkt aufrufen).

| Teil | Menge | ca. € | Worauf achten | Amazon | AliExpress |
|---|---|---|---|---|---|
| **Statt** GN 1/6: Edelstahl-Gastronormbehälter GN 1/2, 150 mm tief | 1 | 15–25 | Außenmaß 325 × 265 mm, ca. 9,5 l | [Suche](https://www.amazon.de/s?k=GN+1%2F2+150+mm+Edelstahl) | – |
| Steckernetzteil 12 V, **mind. 2 A** (24 W), 1,5 A reichen hier nicht | 1 | 7–10 | Stecker 5,5 × 2,1 mm, Plus innen | [Suche](https://www.amazon.de/s?k=Netzteil+12V+2A+5.5x2.1) | [Suche](https://de.aliexpress.com/w/wholesale-12V-2A-power-adapter-5.5x2.1-EU.html) |
| LED-Leiste 12 V, ca. 150 mm, ca. 6 W (dieselben wie klein) | 2 | 10–20 | Kabel je mind. 80 cm, sonst mit WAGO verlängern | [Suche](https://www.amazon.de/s?k=LED+Pflanzenlicht+Leiste+12V+Vollspektrum) | [Suche](https://de.aliexpress.com/w/wholesale-LM301H-12V-led-bar.html) |
| Alu-Profil 17 × 8 mm mit Diffusor | 2 × 150 mm | 3–8 | ein 0,5-m-Stück reicht für beide | [Suche](https://www.amazon.de/s?k=Aluprofil+LED+17x8+Diffusor) | [Suche](https://de.aliexpress.com/w/wholesale-aluminum-led-profile-17x8.html) |
| **Neu:** Mini-Tauchpumpe 12 V, bürstenlos, ca. 3 bis 5 W | 1 | 5–12 | höchstens 0,4 A, Förderhöhe mind. 1 m, Auslass ca. 8 mm, Kabel mit offenen Enden und mind. 1 m lang, für Dauerbetrieb im Wasser („submersible“). z. B. Bauform DC30A-1230 | [Suche](https://www.amazon.de/s?k=12V+b%C3%BCrstenlose+Tauchpumpe+mini) | [Suche](https://de.aliexpress.com/w/wholesale-DC30A-1230-12V-brushless-pump.html) |
| **Neu:** Silikonschlauch 8 × 12 mm (innen × außen) | 0,5 m | 3–5 | passt auf den Pumpenauslass und stramm in den Verteiler | [Suche](https://www.amazon.de/s?k=Silikonschlauch+8x12) | [Suche](https://de.aliexpress.com/w/wholesale-silicone-tube-8x12mm.html) |
| **Neu:** Aquarium-Silikonschlauch 4 × 6 mm | 3 m | 3–5 | wird mit der Schere in 8 Stücke geschnitten | [Suche](https://www.amazon.de/s?k=Aquarium+Silikonschlauch+4x6) | [Suche](https://de.aliexpress.com/w/wholesale-silicone-tube-4x6mm-aquarium.html) |
| Qwiic-Kabel | 1 | 1–3 | bei der großen Version reichen 200 bis 300 mm (Sensor sitzt im selben Modul wie die Platine) | [Suche](https://www.amazon.de/s?k=Qwiic+Kabel+JST+SH+4+pin) | [Suche](https://de.aliexpress.com/w/wholesale-qwiic-cable-jst-sh-4pin.html) |
| optional: WAGO 221-412 | 2 bis 4 | 2–4 | zum Verlängern von LED- oder Schwimmerkabel | [Suche](https://www.amazon.de/s?k=WAGO+221-412) | – |
| Kokos-Quelltöpfe ⌀ 3,4 cm | 1 Pack | 5–8 | 8 pro Durchgang | [Amazon](https://amzn.eu/d/09cLM0k4) | – |
| Filament PETG | 2 Rollen (1 kg) | 30–40 | ca. 1,7 bis 2,2 kg für alle Teile; eine Rolle dunkel für den Deckel | [Suche](https://www.amazon.de/s?k=PETG+Filament+1.75+1kg+schwarz) | [Suche](https://de.aliexpress.com/w/wholesale-PETG-filament-1.75-1kg.html) |
| **Entfällt:** M3-Schrauben-Set | – | – | die große Version braucht keine einzige Schraube | – | – |

Steuerplatine, XIAO ESP32C3, Luftsensor SHT40, DS18B20 und Schwimmerschalter (mit seiner M10-Mutter) sind
dieselben wie bei der kleinen Version.

**Grobe Summe, alles neu gekauft:** ca. 140 bis 220 €. Davon Technik, Platine und Behälter ca. 70 bis 115 €,
der Rest ist Filament, Dünger und Saatgut, das für mehrere Durchgänge reicht.

**Strom:** 2 LED-Leisten zusammen ca. 1 A, die Pumpe ca. 0,3 A während sie läuft, der XIAO unter 0,1 A.
Zusammen höchstens ca. 1,4 A. Darum das 2-A-Netzteil, und darum hat die Platine seit dieser Version eine
2-A-Sicherung (F1, siehe [`hardware/platine/README.md`](../hardware/platine/README.md)).

## Teile drucken

Alle Dateien liegen in [`3d-druck/stl_gn1_2/`](../3d-druck/stl_gn1_2/) (Stil Apple), für Braun in `stl_gn1_2_braun/`, für Riffel in `stl_gn1_2_riffel/`. Material PETG oder ASA, nicht PLA.
Jedes Teil passt auf ein Druckbett mit 220 × 220 mm (Bambu Lab A1 und X1C, Prusa MK4, Ender 3 usw.).
Der Pfosten ist 260 mm lang und liegt diagonal.

| Datei | Anzahl | Hinweis |
|---|---|---|
| `frame_q1` bis `frame_q4` | je 1 | stehend, ohne Stützen. Mit Schwalbenschwanz-Feder und -Nut |
| `lid_q1` bis `lid_q4` | je 1 | Oberseite aufs Bett, dunkles Filament. Mit Puzzle-Nasen |
| `side_module` | 2 | auf der Innenseite liegend |
| `module_cover` | 2 | Sichtseite aufs Bett, Rastzungen nach oben |
| `post` | 2 | liegend, flache Rückseite aufs Bett, diagonal |
| `bend` | 2 | flach |
| `bar_l`, `bar_r` | je 1 | liegend, flache Rückseite aufs Bett |
| `plug` | 5 | stehend. Mit Rastnasen, keine Schrauben |
| `led_carrier` | 1 | Rinnen nach oben |
| `led_clip` | 2 | flach |
| `post_spacer` | 0 bis 4 | Distanzringe für die Höhenstufe |
| `pump_hub` | 1 | Zapfen nach unten, ohne Stützen |
| `float_stalk` | 1 | stehend, Kragen unten |
| `net_pot` | bis 8 | Boden aufs Bett. Mit Kerbe für den Tropfschlauch |
| `plug_pot` | nach Bedarf | Blindstopfen für leere Pflanzlöcher |
| `plug_fill` | 1 | Stopfen Nachfüllport |
| optional `post_ext` | 2 | +100 mm für hohe Pflanzen, dazu 2 weitere `plug` |

**Erst zur Probe:** zwei benachbarte Rahmenviertel drucken (zum Beispiel `frame_q1` und `frame_q2`) und
zusammenstecken. Geht es zu stramm oder zu locker, in [`3d-druck/smart_garden.scad`](../3d-druck/smart_garden.scad)
oben `fit` ändern (Standard 0,2 mm Spiel je Seite) und neu exportieren.

## Das Stecksystem

![Stecksystem GN 1/2](../3d-druck/stecksystem_gn1_2.png)

Alles wird von oben senkrecht zusammengesteckt. Nichts wird geschraubt.

![Rahmen: das letzte Viertel (orange) wird von oben eingeschoben](../3d-druck/montage_gn1_2.png)

1. **Rahmen:** An den Fugen sitzen innen senkrechte Schwalbenschwanz-Federn und -Nuten. Die Nuten sind
   unten offen, so dass jedes neue Viertel von oben über die Federn der schon stehenden Teile gleitet.
   Die Reihenfolge ist fest: `frame_q1` (zwei Federn) auf den Tisch stellen, `frame_q2` von oben daneben
   aufschieben, dann `frame_q3` neben q2, zuletzt `frame_q4` (zwei Nuten) in die Lücke zwischen q3 und q1.
   Jedes Viertel so weit schieben, bis es auf dem Tisch steht. Den Rahmen danach nicht am oberen Rand
   hochheben, sondern von unten.
2. **Behälter einsetzen.** Er hängt mit seinem Rand auf der umlaufenden Auflage und hält die Viertel
   zusätzlich zusammen.
3. **Seitenmodule:** Außen an den kurzen Seiten des Rahmens sitzen je zwei Schienen. Das Modul von oben
   auf die Schienen setzen und nach unten schieben, bis es auf dem Tisch steht.
4. **Deckel:** Die vier Viertel werden wie ein Puzzle von oben eingelegt. Die runden Nasen liegen oben,
   darunter trägt ein dünner Boden im Nachbarteil. Reihenfolge: `lid_q1` (nur Böden), dann `lid_q2` und
   `lid_q4`, zuletzt `lid_q3` (zwei Nasen).
5. **Außendeckel der Module:** eindrücken, bis die vier Rastzungen einrasten. Zum Öffnen unten an der
   Fingermulde ziehen.
6. **Lampenbogen:** Die Steckverbinder (`plug`) haben Rastnoppen, die in die Löcher auf der flachen
   Rückseite der Profile einrasten. Zusammenstecken, bis es klickt. Zum Lösen die Nase mit einem Zahnstocher durch das
   Loch drücken.
7. **Höhe:** Ohne Ring steht der Bogen auf der untersten Stufe. Für die nächste Stufe vor dem Aufsetzen je
   Hülse einen Distanzring (`post_spacer`) hineinfallen lassen, für die höchste zwei.
8. **LED-Träger:** die beiden Alu-Profile in die Rinnen drücken, den Träger von unten an den Querträger
   halten und die beiden Klammern (`led_clip`) von oben über den Querträger drücken, bis die Haken unter
   der Trägerplatte einrasten.
9. **Steuerplatine:** wird auf die vier Zapfen im rechten Modul gelegt, die Kabel in den Klemmen halten sie.

## Pumpe, Schläuche und Schwimmer

1. **Schwimmer:** Die M10-Mutter des Schwimmerschalters in den Sechskant unten im Halter `float_stalk`
   drücken. Das Kabel des Schwimmers von unten durch den Halter fädeln und den Schwimmer in die Mutter
   drehen (den ganzen Schwimmer drehen, ein paar Umdrehungen reichen). Den Halter von oben in das große
   Loch im Deckel stecken, der Kragen liegt oben auf. Ist das Kabel zu kurz bis zum rechten Modul,
   mit einer WAGO 221-412 verlängern.
2. **Pumpe:** mit ihren Saugnäpfen mittig auf den Behälterboden setzen. Den 8/12-Schlauch auf den Auslass
   stecken und so kürzen, dass er gerade bis knapp über den Deckel reicht.
3. **Verteiler:** den Schlauch von unten in den Zapfen des Verteilers (`pump_hub`) drücken und den
   Verteiler in das Loch in der Deckelmitte stecken.
4. **Tropfschläuche:** den 4/6-Schlauch mit der Schere in 8 Stücke schneiden, passend vom Verteiler bis
   in den jeweiligen Pflanzkorb. Ein Ende stramm in eine Öffnung oben am Verteiler drücken, das andere in
   die Kerbe am Rand des Pflanzkorbs klemmen, sodass es auf den Quelltopf zeigt. Bleibt ein Platz leer,
   den Schlauch dieses Platzes in den Nachfüllport hängen.
5. **Kabel:** Pumpen-, Schwimmer- und Temperaturkabel laufen unter dem Deckel zur rechten Kabelkerbe und
   ins rechte Modul.

## Anschließen: was anders ist

| Was | Klemme | Wie |
|---|---|---|
| beide LED-Leisten | **J3** | beide roten Adern links (+12 V), beide schwarzen rechts (−), je zwei Adern in eine Klemme. Passen sie nicht zusammen hinein: mit zwei WAGO 221-413 zusammenführen und je ein kurzes Stück Kabel zur Klemme |
| Pumpe | **J4** | links Rot (+12 V), rechts Schwarz (−). Auf die Farben achten: bürstenlose Pumpen haben eine eingebaute Elektronik und können falsch herum kaputtgehen |
| Luftsensor SHT40 | J7 | Der Sensor kommt oben ins rechte Modul hinter die Lüftungsschlitze, weit weg von der Platine. Das linke Modul bleibt leer und nimmt bei Bedarf überlange Kabel auf |

Schwimmer (J6) und DS18B20 (J5) wie bei der kleinen Version.

## Firmware und App

- **Firmware:** wie in der [Aufbauanleitung](aufbauanleitung.md#7-firmware-aufspielen), aber mit
  `pio run -e gn12 -t upload`. Die Variante `gn12` schaltet die Pumpe an J4 und meldet sich als
  `gn12-c3`.
- **Pumpe testen:** In Home Assistant gibt es einen Schalter „Pumpe“. Ohne Home Assistant läuft sie
  nach dem Einschalten und bei Tag sofort einmal 15 Sekunden.
- **App:** Sie erkennt die große Version beim Verbinden daran, dass der Garten eine Pumpe meldet. Dann
  rechnet sie mit den Füllmengen der großen Wanne, nennt 8 Pflanzkörbe in der Einkaufsliste und zeigt
  eine Kachel „Pumpe“ (läuft, in X min, Nachtruhe oder aus, Wasser leer).

## Füllmengen (geschätzt, bitte nachmessen)

Der Pflanzkorb endet ca. 105 mm über dem Behälterboden, 1 cm Wasserstand sind etwa 0,65 l.

| Phase | Füllhöhe | Menge |
|---|---|---|
| Keimung | Quelltopf steht ca. 1 cm im Wasser | ca. 7 l |
| Wachstum | ca. 1 cm unter dem Korbboden | ca. 6 l |
| Ernte | ca. 2 cm unter dem Korbboden | ca. 5,5 l |
| Schwimmer meldet „leer“ | ca. 3 cm Restwasser | ca. 2 l |

Wer nachmisst, trägt die Werte in [`app/assets/plans.json`](../app/assets/plans.json) unter `tanks.gn12` ein.

## Offene Punkte

- Stecksystem ausdrucken und das Spiel (`fit`) einstellen.
- Behältermaße der GN-1/2-Wanne unter dem Rand nachmessen (wie bei der kleinen Version).
- Pumpe aussuchen und prüfen, ob 15 Sekunden für 8 Körbe reichen und ob der Verteiler gleichmäßig
  verteilt. Läuft zu viel in die ersten Körbe, die Dauer kürzen oder die Schläuche gleich lang schneiden.
- Füllmengen und Schaltpunkt des Schwimmers mit Messbecher bestimmen.
- Firmware `gn12` für den ESP32 kompilieren und an echter Hardware testen.
