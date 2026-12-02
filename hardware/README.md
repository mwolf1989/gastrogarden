# Hardware: Lampen und Sensoren

Die ausführliche Hardware-Beschreibung (Bauteilliste, Lichtberechnung, Schaltung, Maße) wird zurzeit noch
in einem gemeinsamen Dokument gepflegt und später hierher übernommen.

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
