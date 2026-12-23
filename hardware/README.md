**Deutsch** · [English](README.en.md)

# Hardware: Lampen und Sensoren

Alles zum Einkaufen für einen Garten, mit Links zu Amazon und AliExpress: [`docs/einkaufsliste.md`](../docs/einkaufsliste.md).
Wie man alles anschließt: [`docs/aufbauanleitung.md`](../docs/aufbauanleitung.md).

Die ausführliche Hardware-Beschreibung (Bauteilliste, Lichtberechnung, Schaltung, Maße) wird zurzeit noch
in einem gemeinsamen Dokument gepflegt und später hierher übernommen.

## Ohne Löten: fertig bestückte Steuerplatine

Niemand soll löten müssen. Eine eigene kleine Platine (KiCad, in [`platine/`](platine/README.md)) wird bei einem
Bestückungsdienst wie JLCPCB fertig bestückt bestellt. LED, Sensoren und Netzteil werden nur eingesteckt
oder in Schraubklemmen geklemmt.

Auf der Platine:

- zwei Buchsenleisten für einen aufgesteckten Seeed Studio XIAO ESP32C3 (WLAN, BLE, USB-C zum Flashen).
  Den XIAO gibt es mit fertig eingelöteten Stiftleisten (Seeed 102010633, „Pre-Soldered“); er wird
  aufgesteckt und ist bei einem Defekt in Sekunden getauscht
- DC-Buchse 5,5/2,1 mm für 12 V, Sicherung und Verpolschutz
- 5-V-Regler im 78xx-Format für den XIAO: bestückt ist das Schaltregler-Modul K7805-1000R3 (wird kaum warm);
  ein LM7805 passt auf dieselben drei Löcher, wird warm und ist mit ca. 20 mm höher als das Gehäuse erlaubt
- MOSFET für die LED, ein zweiter für die Pumpe der großen Version (sonst Reserve, z. B. Lüfter)
- Schraubklemmen (3,5 mm) für LED, DS18B20 und Schwimmer, Pullups schon drauf
- Qwiic/STEMMA-QT-Buchse (JST-SH, 4-polig) für den Luftsensor
- Status-LED (Reset- und BOOT-Taster sitzen auf dem XIAO)

Eingesteckt, alles mit fertigem Kabel:

| Teil | Anschluss | ca. € |
|---|---|---|
| Steckernetzteil 12 V, 2 A (mind. 1,5 A) | DC-Buchse | 8 |
| 2 LED-Leisten 12 V LM301H, je ca. 6 W, mit Anschlusskabel | Schraubklemme LED, beide parallel | 20 |
| 2 Alu-Profile 150 mm mit Diffusor | – | 6 |
| Adafruit SHT40 mit Qwiic-Kabel | Qwiic-Buchse | 10 |
| DS18B20 wasserdicht, 3 Adern | Schraubklemme 1-Wire | 3 |
| Schwimmerschalter, 2 Adern | Schraubklemme Schwimmer | 3 |

**Kosten (Schätzung, nicht nachgeschlagen):** JLCPCB fertigt mindestens 5 Platinen, davon mindestens 2
bestückt. 5 bestückte Platinen kosten etwa 60 bis 90 € mit Versand, also 12 bis 18 € je Platine. Mit den
Steckteilen (ca. 50 €) kostet ein Garten rund 60 bis 70 €, wenn man sich die Platinen teilt. Allein bestellt
einmalig etwa 110 bis 140 €.

**Pinbelegung:** siehe unten, `firmware/include/pins.h` gilt. Am XIAO liegen GPIO3 bis 7 auf
D1 bis D5, GPIO8, 9 und 10 auf D8, D9 und D10. GPIO0 und 1 sind am XIAO nicht herausgeführt; als analoge Reserve
bleibt GPIO2 (D0).

**Bauraum (aus dem Platinenentwurf in [`platine/`](platine/README.md)):** Platine 66 × 40 mm, 4 Löcher M3 im
Abstand 59 × 33 mm (je 3,5 mm vom Rand), wie bisher. Höhe mit aufgestecktem XIAO ca. 16 mm. Der XIAO liegt
quer an der linken Kante, sein USB-C zeigt nach links (Mitte ca. 16 mm unter der Oberkante, ca. 13 mm über der
Platine). DC-Buchse (ragt ca. 2 mm über), Schraubklemmen für LED, Reserve und Schwimmer sowie Qwiic an der Unterkante,
DS18B20-Klemme an der rechten Kante. Der XIAO hat keine Antenne auf der Platine, sondern eine beiliegende
Klebeantenne am U.FL-Stecker; die klebt man innen an den Kunststoffdeckel, weg vom Edelstahl.

Zwischenlösung bis die Platine da ist: ESP32-DevKit mit fertig gelöteten Stiftleisten auf einem
Schraubklemmen-Adapterboard mit Dupont-Kabeln. Geht ohne Löten, ist aber größer.

## Große Version GN 1/2 mit Pumpe

Dieselbe Platine, nichts dazu. Unterschiede (alles in [`docs/grosse-version.md`](../docs/grosse-version.md)):

| | GN 1/6 | GN 1/2 |
|---|---|---|
| Netzteil | 12 V, 2 A (mind. 1,5 A) | 12 V, 2 A |
| Licht an J3 | 2 gleiche Leisten parallel, zusammen ca. 12 W (ca. 1 A) | 2 gleiche Leisten parallel, zusammen ca. 12 W (ca. 1 A) |
| J4 | leer | 12-V-Tauchpumpe, bürstenlos, 3 bis 5 W, höchstens 0,4 A (Freilaufdiode D4 ist auf der Platine) |
| Schwimmer | hängt am Halter `float_stalk` tief im Behälter, meldet „leer“ erst bei ca. 2 cm Restwasser | hängt am Halter `float_stalk` tief im Behälter, schützt die Pumpe vor Trockenlauf |
| Luftsensor | innen an der Rückwand, unten auf der Seite ohne Platine | oben im rechten Modul, kurzes Qwiic-Kabel |
| Firmware | `gn16` | `gn12` |

Strombedarf groß: höchstens ca. 1,4 A. Dafür hat die Platine seit dieser Version eine 2-A-Sicherung (F1).

## Pinbelegung (XIAO ESP32C3)

| GPIO | XIAO-Pin | Funktion | Anschluss auf der Platine |
|---|---|---|---|
| 5 | D3 | I²C SDA | Qwiic J7 (SHT40 0x44 oder AHT20 0x38) |
| 6 | D4 | I²C SCL | Qwiic J7, 100 kHz |
| 4 | D2 | 1-Wire DS18B20 | Klemme J5, 4,7-kΩ-Pullup auf 3,3 V |
| 3 | D1 | Schwimmer „Wasser leer“ | Klemme J6, interner Pullup, Schalter gegen GND |
| 7 | D5 | LED-PWM | Klemme J3 über MOSFET, LEDC 1 kHz, 12 Bit |
| 10 | D10 | Pumpe (GN 1/2), sonst Reserve | Klemme J4 über zweiten MOSFET |
| 2 | D0 | Reserve analog | z. B. Bodenfeuchte |
| 8 | D8 | Status-LED | grüne LED auf der Steuerplatine, aktiv LOW |
| 9 | D9 | Bedientaste | BOOT-Taster auf dem XIAO |

Die gleiche Belegung steht im Code in [`firmware/include/pins.h`](../firmware/include/pins.h).
