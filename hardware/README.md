# Hardware: Lampen und Sensoren

Alles zum Einkaufen für einen Garten, mit Links zu Amazon und AliExpress: [`docs/einkaufsliste.md`](../docs/einkaufsliste.md).

Die ausführliche Hardware-Beschreibung (Bauteilliste, Lichtberechnung, Schaltung, Maße) wird zurzeit noch
in einem gemeinsamen Dokument gepflegt und später hierher übernommen.

## Ohne Löten: fertig bestückte Steuerplatine

Niemand soll löten müssen. Eine eigene kleine Platine (KiCad, in [`platine/`](platine/README.md)) wird bei einem
Bestückungsdienst wie JLCPCB fertig bestückt bestellt. LED, Sensoren und Netzteil werden nur eingesteckt
oder in Schraubklemmen geklemmt. Damit entfallen Pos. 1, 3, 6 und 10 der Liste unten.

Auf der Platine:

- zwei Buchsenleisten für einen aufgesteckten **Seeed Studio XIAO ESP32C3** (WLAN, BLE, USB-C zum Flashen).
  Den XIAO gibt es mit fertig eingelöteten Stiftleisten (Seeed 102010633, „Pre-Soldered“); er wird einfach
  aufgesteckt und ist bei einem Defekt in Sekunden getauscht
- DC-Buchse 5,5/2,1 mm für 12 V, Sicherung und Verpolschutz
- 5-V-Regler im 78xx-Format für den XIAO: bestückt ist das Schaltregler-Modul K7805-1000R3 (wird kaum warm);
  ein LM7805 passt auf dieselben drei Löcher, wird warm und ist mit ca. 20 mm höher als das Gehäuse erlaubt
- MOSFET für die LED, ein zweiter als Reserve (Mini-Pumpe oder Lüfter)
- Schraubklemmen (3,5 mm) für LED, DS18B20 und Schwimmer, Pullups schon drauf
- Qwiic/STEMMA-QT-Buchse (JST-SH, 4-polig) für den Luftsensor
- Status-LED (Reset- und BOOT-Taster sitzen auf dem XIAO)

Eingesteckt, alles mit fertigem Kabel:

| Teil | Anschluss | ca. € |
|---|---|---|
| Steckernetzteil 12 V, 1,5 A | DC-Buchse | 8 |
| LED-Leiste 12 V LM301H, ca. 6 W, mit Anschlusskabel | Schraubklemme LED | 10 |
| Alu-Profil 150 mm mit Diffusor | – | 3 |
| Adafruit SHT40 mit Qwiic-Kabel | Qwiic-Buchse | 10 |
| DS18B20 wasserdicht, 3 Adern | Schraubklemme 1-Wire | 3 |
| Schwimmerschalter, 2 Adern | Schraubklemme Schwimmer | 3 |

**Kosten (Schätzung, nicht nachgeschlagen):** JLCPCB fertigt mindestens 5 Platinen, davon mindestens 2
bestückt. 5 bestückte Platinen kosten etwa 60 bis 90 € mit Versand, also 12 bis 18 € je Platine. Mit den
Steckteilen (ca. 37 €) kostet ein Garten rund 50 bis 55 €, wenn man sich die Platinen teilt. Allein bestellt
einmalig etwa 100 bis 130 €.

**Pinbelegung:** unverändert wie unten, `firmware/include/pins.h` bleibt gültig. Am XIAO liegen GPIO3 bis 7 auf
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

## Kurzfassung GN 1/6

| Pos. | Bauteil | Menge | ca. € |
|---|---|---|---|
| 1 | ESP32-C3 Super Mini | 1 | 5 |
| 2 | Steckernetzteil 12 V, 1,5 A | 1 | 8 |
| 3 | Step-down 12 V auf 5 V (MP1584-Modul) | 1 | 2 |
| 4 | LED-Leiste 12 V Samsung LM301H, ca. 150 mm, ca. 6 W | 1 | 10 |
| 5 | Alu-Profil 17 × 8 mm mit Diffusor, 150 mm | 1 | 3 |
| 6 | MOSFET AO3400A oder IRLB8721 + 100 Ω und 10 kΩ | 1 | 2 |
| 7 | Luftsensor AHT20 oder SHT40 | 1 | 2 bis 8 |
| 8 | DS18B20 wasserdicht, 1 m | 1 | 3 |
| 9 | Schwimmerschalter PP, M10 („Wasser leer“) | 1 | 3 |
| 10 | Kleinteile: Lochraster, DC-Buchse, Sicherung 1 A, Klemmen, Kabel | 1 | 8 |

## Pinbelegung ESP32-C3 Super Mini

| GPIO | Funktion | Hinweis |
|---|---|---|
| 5 | I²C SDA | AHT20 0x38 oder SHT40 0x44 |
| 6 | I²C SCL | 100 kHz |
| 4 | 1-Wire DS18B20 | 4,7 kΩ Pullup auf 3,3 V |
| 3 | Schwimmer „Wasser leer“ | interner Pullup, Schalter gegen GND |
| 7 | LED-PWM | LEDC 1 kHz, 12 Bit |
| 10 | Reserve | z. B. Luftpumpe oder Lüfter |
| 0, 1 | Reserve analog | z. B. Bodenfeuchte |
| 8 | Status-LED | auf dem Board |
| 9 | Bedientaste | BOOT-Taster |

Die gleiche Belegung steht im Code in [`firmware/include/pins.h`](../firmware/include/pins.h).
