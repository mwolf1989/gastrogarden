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
| 4 | DC-Buchse mit Schraubklemme | 1 | [Suche](https://www.amazon.de/s?k=DC+Buchse+5%2C5+x+2%2C1+mm+Schraubklemme+weiblich) | **Buchse** (weiblich), 5,5 × 2,1 mm, Querschnitt höchstens **13 × 11 mm** (nur für GN 1/2 zwingend) | Stecker (männlich), breite Bauform wie Delock 65524 (18 × 15 mm) |
| 5 | LED-Streifen, 1 m genügt | 1 | [Suche](https://www.amazon.de/s?k=LED+Streifen+12V+2835+240+LEDs%2Fm+4000K+10mm+IP20) | **12 V**, einfarbig 4000 bis 6500 K, 240 LEDs/m, mind. **14 W/m**, **10 mm** breit, IP20 (ohne Silikon), teilbar alle 2,5 cm oder feiner | 24 V, 5 V/USB, RGB oder WS2812, schmale COB-Streifen (5 oder 8 mm), Silikonhülle (Klemme greift nicht) |
| 6 | Anschlussklemme für den Streifen | 3 | [Suche](https://www.amazon.de/s?k=LED+Streifen+Verbinder+10mm+2+polig+l%C3%B6tfrei+Streifen+zu+Kabel) | **2-polig**, **10 mm**, zum Einlegen eines eigenen Kabels, höchstens ca. **15 mm breit, 7 mm hoch** und 20 mm lang ab Blechende | 8 mm, 3-, 4- oder 5-polig, Streifen auf Streifen, L- und T-Stücke |
| 7 | 2-adriges Kabel 0,32 mm² (22 AWG) | 4 m | [Suche](https://www.amazon.de/s?k=Silikonkabel+2-adrig+22AWG+0%2C32mm%C2%B2+rot+schwarz+5m) | verzinntes Kupfer, rot/schwarz, dünn und weich: drei Kabel laufen durch Lampenarm und Pfosten | CCA (verkupfertes Aluminium), 0,5 mm² oder dicker |
| 8 | Hebelklemmen WAGO 221-413 und 221-415 | 1 × 221-413, 2 × 221-415 | [Suche](https://www.amazon.de/s?k=WAGO+221-413+221-415) | 221-413 mit 3 Anschlüssen für +12 V (EAN der Einzelklemme 4050821808442), 221-415 mit 5 Anschlüssen für Masse und für das geschaltete Plus der drei Streifen | Serie 2273 (nur für starre Drähte) |
| 9 | Alu-Flachstange **40 × 2 mm** | 1 | [Suche](https://www.amazon.de/s?k=Aluminium+Flachstange+40x2+mm) oder Baumarkt | trägt und kühlt die LED-Streifen; auf 150 mm sägen | breiter als 40 mm, dicker als 2 mm, Winkel- oder U-Profil |
| 10 | Wasserstandsanzeiger Leni 12 cm | 1 | [Suche](https://www.amazon.de/s?k=Leni+Wasserstandsanzeiger+12+cm) | Größe **12 cm**, EAN 4004256260115, Rohr ca. 18 mm dick | andere Längen (7, 9, 19 cm) |
| 11 | Behälter HENDI 806630 | 1 | [Suche](https://www.amazon.de/s?k=HENDI+806630) | **GN 1/6, 100 mm tief**, 176 × 162 mm, 1,6 l. [Produktseite](https://www.amazon.de/dp/B06Y27SG7J) | 65 oder 150 mm tief, GN 1/9 |
| 12 | M3-Schrauben-Set | 1 | [Suche](https://www.amazon.de/s?k=M3+Schrauben+Set+Edelstahl+Zylinderkopf+Senkkopf+Muttern+8mm+10mm) | enthält **6 × M3 × 10 Senkkopf** und **9 × M3 × 8 Senkkopf**. Muttern braucht man nicht | Set ohne Senkkopf |
| 13 | Filament ABS, PETG oder ASA | 1 kg | [Suche](https://www.amazon.de/s?k=ABS+Filament+1%2C75+mm+1kg) | 1,75 mm; für den Deckel eine dunkle, lichtdichte Farbe | PLA |
| 14 | Kokos-Quelltöpfe | 1 Pack | [Suche](https://www.amazon.de/s?k=Plantura+Kokos+Quellt%C3%B6pfe) | ⌀ ca. **3,4 cm** (z. B. Plantura) | größere Quelltöpfe, Steinwolle |
| 15 | Flüssiger Hydro-Dünger | 1 | [Suche](https://www.amazon.de/s?k=Hydroponik+D%C3%BCnger+fl%C3%BCssig+Einkomponenten) | ein Mittel für alles (Einkomponenten), für Kräuter und Salat, mit Spurenelementen | normaler Blumendünger, Mehrkomponenten-Set |
| 16 | Saatgut | nach Wunsch | [Suche](https://www.amazon.de/s?k=Kr%C3%A4uter+Saatgut+Basilikum+Petersilie+Schnittlauch) | Kresse, Basilikum, Pflücksalat, Rucola, Petersilie, Schnittlauch | – |

Außerdem aus dem Haushalt: 3 Kabelbinder bis 3 mm breit, eine Säge fürs Alu, eine Spritze 5 ml zum Dosieren.
Dazu 4 selbstklebende Gummifüße, 12 mm Durchmesser und 4 mm hoch.

**DC-Buchse:** Bei GN 1/6 wird sie mit einem Kabelbinder auf `relay_tray` festgezurrt, die genaue Größe ist unkritisch. Nur bei
**GN 1/2** zuerst messen, dann drucken: Die Hülse in `module_cover_lite` ist innen 13,8 × 11,8 mm. Manche
Buchsen sind mit 14 × 13 mm angegeben und passen nicht hinein. Dann `dcl_in` in `smart_garden.scad` anpassen.

**Licht:** Die Lampe hat drei Streifen von je 15 cm. Mit 14,4 W/m sind das zusammen ca. 6,5 W, mit 19 W/m ca. 8,6 W. Die normale
Version hat zwei Leisten mit zusammen ca. 12 W. Darum die Lampe in die unterste Stufe stellen (`post_spacer_6`). Für Kräuter und
Kresse sollte das reichen, ausprobiert ist es nicht.
Gerechnet bringen drei Streifen bei 16 Stunden am Tag ca. 6 bis 10 mol/m². Basilikum braucht ca. 8 bis 10, Salat im Anbau 12 bis 16.

**Streifen anschließen:** Jeder Streifen bekommt eine Klemme und ein eigenes Kabel von ca. 80 cm bis ins Technikfach. Dort kommen
die drei Plusadern mit der Leitung vom Relais in eine 221-415, die drei Minusadern in die andere.

### Passende Artikel

Ausgesucht am 22. Dezember 2026 nach den Angaben bei Amazon. Aufgebaut hat damit noch niemand einen Garten.

| Teil | Artikel | € |
|---|---|---|
| Relaisboard | Uleqqin „LC-Relay-ESP32-2R-D5“ | 12,99 |
| USB-Adapter | AYWHP CP2102 HW-598, 2 Stück | 7,99 |
| Netzteil | Newding 12 V 2 A 24 W | 10,99 |
| DC-Buchse | ERBO DC-Adapter, 20 Stück (10 Buchsen, 10 Stecker) | 7,99 |
| LED-Streifen | Tyun 12 V, 1200 LEDs, 4000K, 5 m | 14,99 |
| Klemmen | RUNCCI-YUN Schraubklemmen 2-polig, 10 mm, 12 Stück | 8,99 |
| Kabel | Haerkn Silikonkabel 22 AWG, 2-adrig, 5 m | 6,98 |
| Hebelklemmen | WAGO 221-413, 50 Stück (gebraucht wird eine, die zwei 221-415 kommen dazu) | 15,49 |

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

### GN 1/6

Gehäuse, Rückwand, Lampenarme, Pfosten, Pflanzkörbe und Stopfen sind dieselben wie bei der normalen Version. Diese Teile werden
getauscht, sie liegen in jedem Stil-Ordner:

![Lite-Garten GN 1/6 mit Wasserstandsanzeiger](../3d-druck/lite_gn1_6.jpg)

| Teil | Menge | statt | Was anders ist |
|---|---|---|---|
| `lid_cover_lite` | 1 | `lid_cover` | Abdeckung mit 24-mm-Loch für den Wasserstandsanzeiger |
| `relay_tray` | 1 | Steuerplatine | Träger fürs Relaisboard, kommt aufrecht auf die vier Abstandshalter im Technikfach. Platz für Boards bis ca. 74 × 48 mm und **21 mm Höhe** |
| `gauge_ring` | 1 | `float_stalk` | Kragen nach unten drucken. Hält den Wasserstandsanzeiger im 25-mm-Loch des Deckels |
| `lamp_hood_lite` | 1 | `lamp_hood` | 203 mm breite Haube für drei LED-Streifen auf einer Alu-Flachstange, Öffnung nach unten |
| `led_tab_lite` | 3 | `led_clamp` | Haltelaschen für die Flachstange, 100 % Füllung |

**Vor dem Druck der Haube die LED-Klemmen messen.** Vorgesehen sind je Klemme 20 mm Länge ab Blechende, 15 mm Breite und
7 mm Höhe (Annahme). Sind sie länger, ändert man `clip_l` in `lampe_lite.part.txt`, siehe [Quelle](../3d-druck/quelle_gn1_6/README.md).

Der `relay_tray` der alten Version und der von GN 1/2 passen hier nicht.

### GN 1/2

Die Lite-Fassungen der Teile tragen die Endung `_lite` und liegen in jedem Stil-Ordner. Sie ersetzen die
normalen Teile. Alles andere (Rahmen, Bogen, Pflanzkörbe, Stopfen) bleibt gleich. `float_stalk` entfällt.
Das Modul mit dem Relaisboard sitzt von vorne gesehen **rechts**. In der Tabelle heißt es „Technikmodul“, das andere „leeres Modul“.

| Teil | Menge | statt | Was anders ist |
|---|---|---|---|
| `lid_q1_lite` … `lid_q4_lite` | je 1 | `lid_q1` … `lid_q4` | kein 7-mm-Loch für den Temperaturfühler, keine Kabelkerbe links, die Kerbe rechts bleibt für die Pumpe |
| `side_module_lite` | 2 | `side_module` | ohne USB-Fenster, das Lochraster geht durch |
| `module_cover_lite` | 1 | `module_cover` | fürs Technikmodul. Innen eine Hülse für die DC-Buchse mit Schraubklemme, Loch dafür mittig über dem Relaisboard. Sichtseite aufs Bett, Hülse nach oben |
| `module_cover_blind_lite` | 1 | `module_cover` | fürs leere Modul, ohne Loch |
| `relay_tray` | 1 | – | Trägerplatte, liegt flach. Kommt statt der Steuerplatine auf die vier Abstandshalter im Technikmodul |
| `gauge_ring` | 1 | `float_stalk` | Kragen nach unten drucken. Hält den Wasserstandsanzeiger im 25-mm-Loch des Deckels |

Die Hülse in `module_cover_lite` ist innen 13,8 × 11,8 mm groß und hat oben einen Federschlitz. Gängige Buchsen mit Schraubklemme
sind ca. 13 × 11 mm im Querschnitt (Händlerangaben, nicht nachgemessen). Die Buchse wird von innen
eingeschoben, bis sie am Deckel anliegt, der Netzteilstecker kommt von außen durchs 11-mm-Loch. Passt sie
nicht, in `smart_garden.scad` `dcl_in` ändern und mit `-D lite=true` neu exportieren.

### Beide Größen

**Nachgießen:** über die Nachfüllöffnung (ca. 25 mm, Stopfen `plug_fill`), bis der Anzeiger auf „Max“ steht.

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

## Lampe bauen (GN 1/6)

Das ersetzt in der [Aufbauanleitung](aufbauanleitung.md#5-lampe-bauen) die Schritte 1 bis 5. Ab Schritt 6 geht es dort weiter, mit drei
Kabeln statt zwei.

![Lite-Lampe von unten mit drei LED-Streifen](../3d-druck/lampe_lite_gn1_6.jpg)

1. Alu-Flachstange 40 × 2 mm auf 150 mm sägen, entgraten und fettfrei abwischen.
2. Drei LED-Streifen auf ca. 16 cm schneiden, nur an den markierten Stellen. Drei Kabel auf je ca. 80 cm schneiden.
3. Streifen längs aufs Blech kleben, Mitte zu Mitte 12 mm, der mittlere genau in der Mitte. Am Klemmenende steht jeder Streifen
   ca. 8 mm über. Beim vorderen und hinteren Streifen ist das rechts, beim mittleren links, weil die Klemmen breiter sind als
   die Streifen. Klemmen noch nicht aufsetzen.
4. Arme in die Haube (`lamp_hood_lite`) stecken und von unten mit je 1 × M3 × 8 Senkkopf sichern.
5. **Alle drei Kabel zusammen einziehen**, vom Loch rechts in der Haube durch den rechten Arm. Enden leicht versetzt an einen steifen
   Draht kleben und durchziehen. Danach die Klemmen anschließen und auf die Streifen setzen. Das Kabel der linken Klemme läuft oben über das Blech.
6. Blech gerade in die Haube heben, Licht nach unten, und 3 mm nach vorn schieben, bis es über den drei Keilen liegt. Hinten die drei
   Laschen (`led_tab_lite`) mit je 1 × M3 × 8 Senkkopf festschrauben. Der kleine Steg zeigt nach oben und liegt hinter dem Blech.
   Kein Kabel einklemmen.

## Einbauen und anschließen

1. **Board befestigen:**
   - **GN 1/6:** Zuerst drei Kabelbinder lose durch die Schlitze im `relay_tray` fädeln, zwei fürs Board, einen an der Zunge.
     Dann den Träger mit 4 × M3 × 8 Senkkopf aufrecht auf die vier Abstandshalter im Technikfach schrauben, die Zunge zeigt nach
     unten. Zuletzt das Board auflegen und festzurren, weil es die Schrauben verdeckt.
   - **GN 1/2:** Board mit zwei Kabelbindern auf `relay_tray` zurren, Schraubklemmen der Relais zum Außendeckel. Die Trägerplatte kommt wie die Steuerplatine auf die vier Zapfen im Technikmodul.
2. **DC-Buchse:** bei GN 1/6 mit dem dritten Kabelbinder auf die Zunge des Trägers zurren, das Netzteilkabel läuft
   durch die Kerbe unten in der Rückwand. Bei GN 1/2 von innen in die Hülse am Außendeckel des Technikmoduls schieben.
3. **Strom und Licht:** Das Netzteil ist noch nicht eingesteckt. Von **+** der Buchse zu einer Hebelklemme; von dort zum
   Stromeingang des Boards (+) und zu **COM** von Relais 1 (bei GN 1/2 auch zu COM von Relais 2). Von **−**
   über eine 221-415 zum Board (−) und zum Minus der LED-Streifen (und der Pumpe).
   **NO** von Relais 1 an Plus der LED-Streifen, bei GN 1/6 über die zweite 221-415.
4. **Pumpe (nur GN 1/2):** **NO** von Relais 2 an Plus der Pumpe.
5. **Wasserstand:** `gauge_ring` ins 25-mm-Loch im Deckel, bei GN 1/6 darüber die Abdeckung `lid_cover_lite` aufsetzen.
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
  OpenSCAD in Einbaulage geprüft: Es passt in GN 1/2 Riffel. Bei
  GN 1/2 Apple und Braun stößt es mittig aufgelegt an die Verstärkung der Schienennut, weil es 3 mm breiter
  ist als die bisher angenommenen 45 mm. Dort passt es nur, wenn es 2 mm zum Außendeckel hin über die
  Trägerplatte übersteht und 10 bis 11 mm vom vorderen Ende der Platte beginnt; Luft zur Wand dann nur ca.
  0,6 mm. Erst am echten Board nachmessen. Allgemein passt ein Board bis 45 × 90 × 24 mm in alle Module von GN 1/2.
- GN 1/6: Der Träger hat Platz für 74 × 50 mm, mehr als ca. 21 mm Bauhöhe über dem Träger geht nicht. Die Höhe des Boards samt Relais ist nicht
  nachgemessen, vor dem Kauf im Angebot nachsehen.
- Maße der gekauften DC-Buchse und der LED-Klemmen (angenommen 20 × 15 × 7 mm).
- Ob drei Kabel mit 0,32 mm² zusammen bequem durch den Kanal im Steckverbinder (5,2 × 6,7 mm) gehen, und wie warm die Haube wird.
- Durchmesser und Länge des Leni-Anzeigers (ca. 18 mm dick) und die passende Größe für GN 1/2.
- Die Firmware ist für das Board kompiliert, aber nicht auf echter Hardware getestet.
