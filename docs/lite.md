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

## Einkaufsliste (statt Pos. 1 und 1b der normalen Liste)

Preise sind Schätzungen, die Links sind Suchlinks.

| Teil | Menge | ca. € | Worauf achten | Amazon | AliExpress |
|---|---|---|---|---|---|
| **ESP32-Relaisboard, 2 Kanäle** (z. B. LC Technology „ESP32 Relay X2“) | 1 | 8–15 | ESP32-WROOM, 2 Relais, Eingang mit **12 V** (je nach Händler 7–30 V oder 5–60 V), höchstens 45 × 90 mm | [Suche](https://www.amazon.de/s?k=ESP32+Relais+Modul+2+Kanal+DC+5-60V) | [Suche](https://de.aliexpress.com/w/wholesale-ESP32-relay-x2-DC5-60V.html) |
| USB-Seriell-Adapter 3,3 V (CP2102 oder CH340) mit Steckkabeln | 1 | 3–5 | nur zum ersten Aufspielen; auf **3,3 V** stellen | [Suche](https://www.amazon.de/s?k=CP2102+USB+TTL+Adapter) | [Suche](https://de.aliexpress.com/w/wholesale-CP2102-USB-TTL.html) |
| DC-Buchse 5,5 × 2,1 mm mit Schraubklemme | 1 | 1–2 | Adapter-Buchse, Netzteil steckt hinein | [Suche](https://www.amazon.de/s?k=DC+Buchse+5.5x2.1+Schraubklemme) | [Suche](https://de.aliexpress.com/w/wholesale-DC-female-5.5x2.1-screw-terminal.html) |
| Hebelklemmen (Wago 221, 3-fach) | 2 | 2 | verbinden +12 V zu Board und Relais ohne Löten | [Suche](https://www.amazon.de/s?k=Wago+221-413) | – |
| Kabelbinder, bis 5 mm breit | 2 | – | halten das Board auf der Trägerplatte | – | – |
| **Wasserstandsanzeiger Hydrokultur**, Leni Größe 12 cm (EAN 4004256260115, Art.-Nr. P 6222) | 1 | 3–6 | für GN 1/6. Für GN 1/2 (150 mm tief) eine längere Größe, z. B. 19 cm (nicht geprüft) | [Suche](https://www.amazon.de/s?k=Leni+Wasserstandsanzeiger+12+cm) | – |

Netzteil, LED-Leiste, Behälter und alles andere wie in der [Einkaufsliste](einkaufsliste.md). Luftsensor,
DS18B20, Qwiic-Kabel und Schwimmerschalter entfallen.

## Drucken

Die Lite-Fassungen der Teile tragen die Endung `_lite` und liegen in jedem Stil-Ordner. Sie ersetzen die
normalen Teile. Alles andere (Rahmen, Bogen, Pflanzkörbe, Stopfen) bleibt gleich. `float_stalk` entfällt.

![Lite-Teile im Vergleich](../3d-druck/lite_teile.png)

| Teil | Menge | statt | Was anders ist |
|---|---|---|---|
| `lid_lite` (GN 1/2: `lid_q1_lite` … `lid_q4_lite`) | 1 (4) | `lid` | kein 7-mm-Loch für den Temperaturfühler, keine Kabelkerbe links. Die Kerbe rechts bleibt für Pumpe oder Schwimmer |
| `side_module_lite` | 2 | `side_module` | ohne USB-Fenster vorne, das Lochraster geht durch |
| `module_cover_lite` | 1 | `module_cover` | rechts. Innen eine Hülse für die DC-Buchse mit Schraubklemme, Loch dafür mittig über dem Relaisboard. Sichtseite aufs Bett, Hülse nach oben |
| `module_cover_blind_lite` | 1 | `module_cover` | links, ohne Loch |
| `relay_tray` | 1 | – | Trägerplatte, liegt flach. Kommt statt der Steuerplatine auf die vier Abstandshalter im rechten Modul |
| `gauge_ring` | 1 | `float_stalk` | Kragen nach unten drucken. Hält den Wasserstandsanzeiger im 25-mm-Loch des Deckels |

**Nachgießen:** über die Nachfüllöffnung (25 mm, Stopfen `plug_fill`), bis der Anzeiger auf „Max“ steht.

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
2. Adapter mit Steckkabeln an die Stiftleiste des Boards: **GND an GND, TX an RX, RX an TX**, 5 V an 5 V.
3. Taste **IO0** gedrückt halten, Adapter einstecken, IO0 loslassen.
4. In Chrome oder Edge [esptool-js](https://espressif.github.io/esptool-js/) öffnen, „Connect“,
   `gastrogarden-lite16-komplett.bin` an Adresse **0x0**, „Program“.
5. Adapter abziehen. Die Status-LED des Boards blinkt schnell, wenn man IO0 3 s drückt (Kopplungsmodus).

Selbst bauen: `pio run -e lite16 -t upload` (bzw. `lite12`).

## Einbauen und anschließen

1. Board mit zwei Kabelbindern auf `relay_tray` zurren, Schraubklemmen der Relais zum Außendeckel.
   Die Trägerplatte kommt wie die Steuerplatine auf die vier Abstandshalter im rechten Modul.
2. **Strom:** DC-Buchse mit Schraubklemme von innen in die Hülse am rechten Außendeckel schieben, Netzteil von außen einstecken. Von deren **+** zu einer Hebelklemme; von dort zum
   Stromeingang des Boards (+) und zu **COM** von Relais 1 (bei GN 1/2 auch zu COM von Relais 2). Von **−**
   über die zweite Hebelklemme zum Board (−) und zum Minus der LED-Leiste (und der Pumpe).
3. **Licht:** **NO** von Relais 1 an Plus der LED-Leiste.
4. **Pumpe (nur GN 1/2):** **NO** von Relais 2 an Plus der Pumpe.
5. **Wasserstand:** `gauge_ring` ins 25-mm-Loch im Deckel, den Anzeiger hineinstecken, bis er unten aufsteht.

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
- Die Maße des Boards schwanken je nach Händler. In alle Module aller drei Stile passt ein Board bis
  45 × 90 × 24 mm (geprüft per OpenSCAD in Einbaulage).
- Durchmesser des Leni-Anzeigers (ca. 18 mm) und die passende Größe für GN 1/2.
- Die Firmware ist für das Board kompiliert, aber nicht auf echter Hardware getestet.
