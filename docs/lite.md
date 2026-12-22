**Deutsch** · [English](lite.en.md)

# Lite-Variante: fertiges Relaisboard statt eigener Platine

Die Lite-Variante kommt ohne eigene Platine aus. Ein fertiges ESP32-Board mit zwei Relais schaltet das
Licht nach Zeitplan, bei der großen Version zusätzlich die Pumpe. Die App verbindet sich wie gewohnt über
Bluetooth. Den Wasserstand zeigt ein mechanischer Anzeiger aus der Hydrokultur im Deckel. Gelötet wird nichts.

## Lite oder Steuerplatine?

| | Lite (Relaisboard) | Steuerplatine (XIAO) |
|---|---|---|
| Licht | an/aus nach Zeitplan | dimmbar, mit Sonnenauf- und -untergang |
| Pumpe (GN 1/2) | Relais 2 | MOSFET-Ausgang J4 |
| Sensoren | keine; Wasserstand am Anzeiger ablesen | Luft, Wassertemperatur, Schwimmer mit Warnung in der App |
| Kaufen | einzeln, sofort lieferbar, ca. 10 bis 15 € | bei JLCPCB mindestens 5 Stück, ca. 60 bis 90 € (geteilt 10 bis 16 € plus XIAO) |
| Flashen | einmal mit USB-Seriell-Adapter | per USB-C am XIAO |
| Geräusch | Relais klickt beim Schalten | lautlos |

## Einkaufsliste Amazon

Ein Garten GN 1/6, komplett, ohne Löten. Die Links öffnen eine Amazon-Suche. **Sie sind nicht geprüft**, weil
Amazon sich beim Erstellen nicht aufrufen ließ. Darum stehen hier keine Preise, sondern die Angaben, die beim
gewählten Artikel stimmen müssen.

| # | Teil | Menge | Amazon | Muss stimmen | Nicht kaufen |
|---|---|---|---|---|---|
| 1 | **ESP32-Relaisboard, 2 Relais** | 1 | [Suche](https://www.amazon.de/s?k=ESP32+Relais+Modul+2+Kanal+ESP32-WROOM-32E+DC+5-60V) | Metallmodul mit Aufdruck **ESP32-WROOM-32** (oder 32E), Eingang DC 5–60 V oder 7–60 V, Platine höchstens ca. 74 × 48 mm, Schraubklemmen NO/COM/NC | ESP8266/ESP-12F (sieht fast gleich aus), nur 5 V, 230-V-Eingang, 4 oder 8 Relais, Relaismodul ohne ESP32 |
| 2 | USB-Seriell-Adapter mit Steckkabeln | 1 | [Suche](https://www.amazon.de/s?k=USB+TTL+Adapter+CP2102+3.3V+Dupont+Kabel) | Chip CP2102, CP2104, CH340 oder FT232, Signale mit **3,3 V**, zusätzlich ein 5-V-Pin, Kabel Buchse auf Buchse | RS232- oder RS485-Adapter, Signale nur mit 5 V |
| 3 | Steckernetzteil 12 V, 2 A | 1 | [Suche](https://www.amazon.de/s?k=Steckernetzteil+12V+2A+5%2C5+x+2%2C1+mm+Hohlstecker) | 12 V **Gleichspannung (DC)**, mind. 1,5 A, Hohlstecker **5,5 × 2,1 mm**, Plus innen | Stecker 5,5 × 2,5 mm, 24 V, LED-Trafo mit AC-Ausgang |
| 4 | DC-Buchse mit Schraubklemme | 1 | [Suche](https://www.amazon.de/s?k=DC+Buchse+5%2C5+x+2%2C1+mm+Schraubklemme+weiblich) | **Buchse** (weiblich), 5,5 × 2,1 mm, Querschnitt höchstens **13 × 11 mm** | Stecker (männlich), breite Bauform wie Delock 65524 (18 × 15 mm) |
| 5 | LED-Streifen, 1 m genügt | 1 | [Suche](https://www.amazon.de/s?k=LED+Streifen+12V+4000K+20W%2Fm+10mm+IP20) | **12 V**, einfarbig 4000 bis 6500 K, mind. **18 W/m**, **10 mm** breit, IP20 (ohne Silikon), teilbar alle 5 cm oder feiner | 24 V, 5 V/USB, RGB oder WS2812, Streifen mit nur 5 bis 10 W/m, Silikonhülle (Klemme greift nicht) |
| 6 | Anschlussklemme für den Streifen | 1 | [Suche](https://www.amazon.de/s?k=LED+Streifen+Verbinder+10mm+2+polig+l%C3%B6tfrei+Streifen+zu+Kabel) | **2-polig**, **10 mm**, Streifen auf Kabel; am besten zum Einlegen eines eigenen Kabels (0,5 mm² = AWG 20) | 8 mm, 3-, 4- oder 5-polig, Streifen auf Streifen, L- und T-Stücke |
| 7 | 2-adriges Kabel 0,5 mm² | 2 m | [Suche](https://www.amazon.de/s?k=Goobay+15089+Lautsprecherkabel+2x0%2C5+mm%C2%B2+Kupfer+10m) | Kupfer (CU/OFC), rot/schwarz. Goobay 15089 (10 m, EAN 4040849150890) passt | CCA (verkupfertes Aluminium) |
| 8 | Hebelklemme WAGO 221-413 | 2 | [Suche](https://www.amazon.de/s?k=WAGO+221-413) | 3 Anschlüsse, für +12 V und Masse (EAN der Einzelklemme 4050821808442) | Serie 2273 (nur für starre Drähte) |
| 9 | Alu-Profil mit Abdeckung | 1 | [Suche](https://www.amazon.de/s?k=LED+Aluprofil+17x8+mm+1m+Abdeckung+Aufputz) | außen höchstens **17,4 mm breit** und 8 mm hoch, innen mind. 10 mm breit, Aufputz; auf 150 mm sägen | Einbauprofil mit Rand (ca. 25 mm breit), Eckprofil |
| 10 | Wasserstandsanzeiger Leni 12 cm | 1 | [Suche](https://www.amazon.de/s?k=Leni+Wasserstandsanzeiger+12+cm) | Größe **12 cm**, EAN 4004256260115, Rohr ca. 18 mm dick | andere Längen (7, 9, 19 cm) |
| 11 | Behälter HENDI 806630 | 1 | [Suche](https://www.amazon.de/s?k=HENDI+806630) | **GN 1/6, 100 mm tief**, 176 × 162 mm, 1,6 l. [Produktseite](https://www.amazon.de/dp/B06Y27SG7J) | 65 oder 150 mm tief, GN 1/9 |
| 12 | M3-Schrauben-Set mit Muttern | 1 | [Suche](https://www.amazon.de/s?k=M3+Schrauben+Set+Edelstahl+Zylinderkopf+Senkkopf+Muttern+8mm+10mm) | enthält 8 × M3 × 10 mit Mutter, 4 × M3 × 8 und **2 × M3 × 8 Senkkopf**. Für den Riffel-Stil dazu 8 × M3 × 8, 2 × M3 × 35 mit Mutter und 8 × M3 × 6 | Set ohne Senkkopf |
| 13 | Filament ABS, PETG oder ASA | 1 kg | [Suche](https://www.amazon.de/s?k=ABS+Filament+1%2C75+mm+1kg) | 1,75 mm; für den Deckel eine dunkle, lichtdichte Farbe | PLA |
| 14 | Kokos-Quelltöpfe | 1 Pack | [Suche](https://www.amazon.de/s?k=Plantura+Kokos+Quellt%C3%B6pfe) | ⌀ ca. **3,4 cm** (z. B. Plantura) | größere Quelltöpfe, Steinwolle |
| 15 | Flüssiger Hydro-Dünger | 1 | [Suche](https://www.amazon.de/s?k=Hydroponik+D%C3%BCnger+fl%C3%BCssig+Einkomponenten) | ein Mittel für alles (Einkomponenten), für Kräuter und Salat, mit Spurenelementen | normaler Blumendünger, Mehrkomponenten-Set |
| 16 | Saatgut | nach Wunsch | [Suche](https://www.amazon.de/s?k=Kr%C3%A4uter+Saatgut+Basilikum+Petersilie+Schnittlauch) | Kresse, Basilikum, Pflücksalat, Rucola, Petersilie, Schnittlauch | – |

Außerdem aus dem Haushalt: 2 Kabelbinder bis 5 mm breit, eine Säge fürs Profil, eine Spritze 5 ml zum Dosieren.
Optional 4 selbstklebende Gummifüße, ca. 12 mm Durchmesser und 4 mm hoch.

**DC-Buchse zuerst messen, dann drucken:** Die Hülse in `module_cover_lite` ist innen 13,8 × 11,8 mm. Manche
Buchsen sind mit 14 × 13 mm angegeben und passen nicht hinein. Dann `dcl_in` in `smart_garden.scad` anpassen.

**Licht:** Streifen mit 19 W/m haben auf 150 mm ca. 2,9 W und 430 Lumen (Herstellerangabe eines
19-W/m-Streifens). Das ist halb so viel wie die ursprünglich geplanten 6 W, darum die Lampe in die unterste
Stufe stellen. Für Kräuter und Kresse sollte das reichen, ausprobiert ist es nicht.

**Streifen anschließen:** Mit einer Klemme zum Einlegen eines eigenen Kabels läuft das Kabel in einem Stück bis
ins rechte Modul (mind. 60 cm). Hat die Klemme ein kurzes festes Kabel, braucht man zum Verlängern zusätzlich
**2 × WAGO 221-412**, je eine für Plus und Minus.

Luftsensor, DS18B20, Qwiic-Kabel, Schwimmerschalter, Steuerplatine und XIAO entfallen.

### Alternative: Elektronik bei AliExpress

Preise vom 5. Dezember 2026, Versand meist erst ab 10 € frei.

| Teil | € | Artikel |
|---|---|---|
| ESP32-Relaisboard, 74 × 48 mm laut Maßbild | 5,39 | [EYEWINK](https://de.aliexpress.com/item/1005004191418371.html), gleiches Board: [LOTHYE, 8,39 €](https://de.aliexpress.com/item/1005004429619592.html) |
| USB-Seriell-Adapter CP2104 mit Kabeln | 1,59 | [AliExpress](https://de.aliexpress.com/item/1005009224913166.html) |
| Netzteil 12 V, 2 A (EU-Stecker wählen) | 2,89 | [AliExpress](https://de.aliexpress.com/item/1005007345020406.html) |
| DC-Buchse, 5 Stück, Variante „Weiblich“, ohne Maßangabe | 2,55 | [AliExpress](https://de.aliexpress.com/item/1005002945660878.html) |
| LED-Streifen 12 V, 2835, 240 LEDs/m, neutral- oder kaltweiß, ohne Leistungsangabe | 1,75 | [AliExpress](https://de.aliexpress.com/item/1005005975215427.html) |
| Klemme 10 mm, 2-polig, mit Kabel | 0,28 | [AliExpress](https://de.aliexpress.com/item/1005009641400926.html) |

## Drucken

Die Lite-Fassungen der Teile tragen die Endung `_lite` und liegen in jedem Stil-Ordner. Sie ersetzen die
normalen Teile. Alles andere (Rahmen, Bogen, Pflanzkörbe, Stopfen) bleibt gleich. `float_stalk` entfällt.

**Links oder rechts?** Bei GN 1/6 stehen die Pflanzen vorne, und das Modul mit dem Relaisboard sitzt von vorne
gesehen **links**. Bei GN 1/2 sitzt es **rechts**. In der Tabelle heißt es „Technikmodul“, das andere „leeres Modul“.

![Lite-Garten GN 1/6 mit Wasserstandsanzeiger](../3d-druck/lite_gn1_6.jpg)

| Teil | Menge | statt | Was anders ist |
|---|---|---|---|
| `lid_lite` (GN 1/2: `lid_q1_lite` … `lid_q4_lite`) | 1 (4) | `lid` | kein 7-mm-Loch für den Temperaturfühler. GN 1/2: auch keine Kabelkerbe links, die Kerbe rechts bleibt für die Pumpe |
| `lid_cover_lite` | nur GN 1/6: 1 | `lid_cover` | Blende mit Loch für den Wasserstandsanzeiger |
| `side_module_lite` | 2 | `side_module` | ohne USB-Fenster, das Lochraster geht durch |
| `module_cover_lite` | 1 | `module_cover` | fürs Technikmodul. Innen eine Hülse für die DC-Buchse mit Schraubklemme, Loch dafür mittig über dem Relaisboard. Sichtseite aufs Bett, Hülse nach oben |
| `module_cover_blind_lite` | 1 | `module_cover` | fürs leere Modul, ohne Loch |
| `relay_tray` | 1 | – | Trägerplatte, liegt flach. Kommt statt der Steuerplatine auf die vier Abstandshalter im Technikmodul |
| `gauge_ring` | 1 | `float_stalk` | Kragen nach unten drucken. Hält den Wasserstandsanzeiger im 25-mm-Loch des Deckels |

**Nachgießen:** über die Nachfüllöffnung (ca. 25 mm, Stopfen `plug_fill`), bis der Anzeiger auf „Max“ steht.

Die Hülse ist innen 13,8 × 11,8 mm groß und hat oben einen Federschlitz. Gängige Buchsen mit Schraubklemme
sind ca. 13 × 11 mm im Querschnitt (Händlerangaben, nicht nachgemessen). Die Buchse wird von innen
eingeschoben, bis sie am Deckel anliegt, der Netzteilstecker kommt von außen durchs 11-mm-Loch. Passt sie
nicht, in `smart_garden.scad` `dcl_in` ändern und mit `-D lite=true` neu exportieren.

Der Ring ist für ein Rohr mit ca. 18 mm Durchmesser gemacht (Händlerangabe, nicht nachgemessen). Passt
es nicht, in `3d-druck/smart_garden.scad` `gauge_d` ändern und neu exportieren.

## Firmware aufspielen

Das Relaisboard hat meist kein USB. Darum einmal mit dem USB-Seriell-Adapter, am besten bevor es ins
Gehäuse kommt:

1. Auf GitHub im Reiter **Actions** den letzten grünen Lauf „Firmware“ öffnen und das Artefakt
   `firmware-lite16` laden (GN 1/2 mit Pumpe: `firmware-lite12`).
2. Adapter mit Steckkabeln an die sechs Löcher der Programmier-Leiste („Burn interface“, neben den Tasten): **GND an GND, TX an RX, RX an TX**, 5 V an 5 V.
   Die Stiftleisten liegen beim Board lose bei. Ohne Löten: ein 6er-Stück Stiftleiste lose in die Löcher stecken, die
   Steckkabel aufstecken und die Leiste während des Aufspielens (ca. 1 Minute) leicht schräg andrücken, damit alle
   Stifte Kontakt haben. Bricht es mit einem Fehler ab, einfach noch einmal.
3. Taste **IO0** gedrückt halten, Adapter einstecken, IO0 loslassen.
4. In Chrome oder Edge [esptool-js](https://espressif.github.io/esptool-js/) öffnen, „Connect“,
   `gastrogarden-lite16-komplett.bin` an Adresse **0x0**, „Program“.
5. Adapter abziehen. Die Status-LED des Boards blinkt schnell, wenn man IO0 3 s drückt (Kopplungsmodus).

Selbst bauen: `pio run -e lite16 -t upload` (bzw. `lite12`).

## Einbauen und anschließen

1. Board mit zwei Kabelbindern auf `relay_tray` zurren, Schraubklemmen der Relais zum Außendeckel.
   Die Trägerplatte kommt wie die Steuerplatine auf die vier Abstandshalter im Technikmodul.
2. **Strom:** DC-Buchse mit Schraubklemme von innen in die Hülse am Außendeckel des Technikmoduls schieben, Netzteil von außen einstecken. Von deren **+** zu einer Hebelklemme; von dort zum
   Stromeingang des Boards (+) und zu **COM** von Relais 1 (bei GN 1/2 auch zu COM von Relais 2). Von **−**
   über die zweite Hebelklemme zum Board (−) und zum Minus der LED-Leiste (und der Pumpe).
3. **Licht:** **NO** von Relais 1 an Plus der LED-Leiste.
4. **Pumpe (nur GN 1/2):** **NO** von Relais 2 an Plus der Pumpe.
5. **Wasserstand:** `gauge_ring` ins 25-mm-Loch im Deckel, bei GN 1/6 darüber die Blende `lid_cover_lite` aufsetzen.
   Dann den Anzeiger hineinstecken, bis er unten aufsteht.

Bei Kratky soll der Wasserstand sinken, damit die Wurzeln Luft bekommen. Nachfüllen, wenn der Anzeiger
auf „Min“ steht.

**Optional Schwimmerschalter:** Wer einen Schwimmer hat, steckt ihn an **IO27** und **GND** der Stiftleiste
(Steckkabel und Hebelklemme). Dann warnt die App bei leerem Tank und die Pumpe läuft nicht trocken. Ohne
Schwimmer meldet die Firmware immer „Wasser ok“, die Pumpe der GN 1/2 hat dann keinen Trockenlaufschutz.

## Was die App zeigt

Licht, Zeitplan und Pumpe funktionieren wie gewohnt. Die Kacheln für Luft und Wassertemperatur bleiben
leer („–“). Helligkeit und Sonnenaufgang lassen sich einstellen, wirken aber nicht: Das Relais schaltet ein,
sobald die Rampe beginnt, und aus, wenn sie endet.

## Noch nicht geprüft

- Die Pins (Relais 1 GPIO16, Relais 2 GPIO17, Taste IO0, LED GPIO23) stammen aus der ESPHome-Gerätedatenbank
  für das LC-Technology-Board. Andere Boards können andere Pins haben: dann `firmware/include/pins.h` anpassen.
- Das AliExpress-Board aus der Einkaufsliste ist laut Maßbild des Händlers 74 × 48 mm (nicht nachgemessen). Per
  OpenSCAD in Einbaulage geprüft: Es passt in alle GN-1/6-Module aller drei Stile und in GN 1/2 Riffel. Bei
  GN 1/2 Apple und Braun stößt es mittig aufgelegt an die Verstärkung der Schienennut, weil es 3 mm breiter
  ist als die bisher angenommenen 45 mm. Dort passt es nur, wenn es 2 mm zum Außendeckel hin über die
  Trägerplatte übersteht und 10 bis 11 mm vom vorderen Ende der Platte beginnt; Luft zur Wand dann nur ca.
  0,6 mm. Erst am echten Board nachmessen. Allgemein passt ein Board bis 45 × 90 × 24 mm in alle Module.
- Maße der gekauften DC-Buchse und ob die LED-Klemme am Ende des Alu-Profils unter den LED-Träger passt.
- Durchmesser des Leni-Anzeigers (ca. 18 mm) und die passende Größe für GN 1/2.
- Die Firmware ist für das Board kompiliert, aber nicht auf echter Hardware getestet.
