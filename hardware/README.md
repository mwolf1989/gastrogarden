# Hardware: Lampen und Sensoren

Alles zum Einkaufen für einen Garten, mit Links zu Amazon und AliExpress: [`docs/einkaufsliste.md`](../docs/einkaufsliste.md).

Die ausführliche Hardware-Beschreibung (Bauteilliste, Lichtberechnung, Schaltung, Maße) wird zurzeit noch
in einem gemeinsamen Dokument gepflegt und später hierher übernommen.

## Ohne Löten: fertig bestückte Steuerplatine (Plan)

Niemand soll löten müssen. Eine eigene kleine Platine (KiCad, kommt in diesen Ordner) wird bei einem
Bestückungsdienst wie JLCPCB fertig bestückt bestellt. LED, Sensoren und Netzteil werden nur eingesteckt
oder in Schraubklemmen geklemmt. Damit entfallen Pos. 1, 3, 6 und 10 der Liste unten.

Auf der Platine:

- ESP32-C3-MINI-1 (WLAN, BLE) und USB-C zum Flashen
- DC-Buchse 5,5/2,1 mm für 12 V, Sicherung und Verpolschutz
- Spannungsregler 12 V auf 3,3 V
- MOSFET für die LED, ein zweiter als Reserve (Mini-Pumpe oder Lüfter)
- Schraubklemmen (3,5 mm) für LED, DS18B20 und Schwimmer, Pullups schon drauf
- Qwiic/STEMMA-QT-Buchse (JST-SH, 4-polig) für den Luftsensor
- Status-LED und Taster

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

**Pinbelegung:** unverändert wie unten, USB-C nutzt zusätzlich GPIO18/19. `firmware/include/pins.h` bleibt gültig.

**Bauraum (aus dem Platinenentwurf in [`platine/`](platine/README.md)):** Platine 66 × 40 mm, bis 15 mm hoch,
4 Löcher M3 im Abstand 59 × 33 mm (je 3,5 mm vom Rand). DC-Buchse und USB-C an der linken Kante,
Schraubklemmen für LED, Reserve und Schwimmer sowie Qwiic an der Unterkante, DS18B20-Klemme an der rechten
Kante. Die Antenne des Funkmoduls ragt 6,2 mm über die Oberkante. Controller-Box innen mindestens
76 × 50 × 25 mm mit Öffnungen für DC-Buchse, USB-C und die Klemmen.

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
