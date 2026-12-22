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

## Einkaufsliste

Konkrete Artikel bei AliExpress, Preise vom 5. Dezember 2026 (ändern sich oft). Amazon ließ sich beim
Zusammenstellen nicht aufrufen, dort stehen weiter Suchlinks. Bei AliExpress ist der Versand meist erst ab
10 € Bestellwert frei, darum am besten alles in einer Bestellung.

### Elektronik

| Teil | Menge | € | Artikel | Worauf achten |
|---|---|---|---|---|
| **ESP32-Relaisboard, 2 Kanäle, DC 5–60 V** | 1 | 5,39 | [AliExpress (EYEWINK)](https://de.aliexpress.com/item/1005004191418371.html), gleiches Board: [LOTHYE, 8,39 €](https://de.aliexpress.com/item/1005004429619592.html) | **74 × 48 mm** laut Maßbild des Händlers. Eingang „VCC“ 7–60 V, dazu 5-V-Ausgang. Die Stiftleisten liegen **lose bei** (siehe Firmware aufspielen) |
| USB-Seriell-Adapter mit Steckkabeln | 1 | 1,59 | [AliExpress (CP2104 mit Dupont-Kabeln)](https://de.aliexpress.com/item/1005009224913166.html) | nur zum ersten Aufspielen; Signale mit 3,3 V |
| Steckernetzteil 12 V, 2 A, 5,5 × 2,1 mm | 1 | 2,89 | [AliExpress](https://de.aliexpress.com/item/1005007345020406.html) | EU-Stecker auswählen |
| DC-Buchse 5,5 × 2,1 mm mit Schraubklemme | 1 | 2,55 (5 Stück) | [AliExpress](https://de.aliexpress.com/item/1005002945660878.html), Variante **„Weiblich“** | Händler nennt keine Maße. Die Hülse im Außendeckel ist innen 13,8 × 11,8 mm |
| LED-Streifen 12 V, 2835, **240 LEDs/m**, 1 m | 1 | 1,75 | [AliExpress](https://de.aliexpress.com/item/1005005975215427.html), Variante 12 V, 240 LEDs/m, Neutral- oder Kaltweiß | 150 mm abschneiden (nur an den markierten Schnittstellen). Siehe Hinweis Licht |
| Anschlussklemme für LED-Streifen, 10 mm, 2-polig, mit Kabel | 1 | 0,28 | [AliExpress](https://de.aliexpress.com/item/1005009641400926.html) | Breite passend zum Streifen (10 mm bei 240 LEDs/m) wählen; klemmt ohne Löten |
| 2-adriges Kabel 0,5 mm², ca. 1 m | 1 | 2–4 | [Amazon (Suche)](https://www.amazon.de/s?k=Litze+2+adrig+0.5mm2+rot+schwarz) | verlängert die Klemme bis ins Technikmodul (Kabelweg mind. 60 cm) |
| Hebelklemmen Wago 221-413 (3-fach), dazu 1 × 221-412 | 3 | ca. 2 | [Amazon (Suche)](https://www.amazon.de/s?k=Wago+221-413), [AliExpress (Set, „Original“ laut Händler)](https://de.aliexpress.com/item/1005012139261623.html) | 2 × 221-413 für +12 V und Masse, 1 × 221-412 für die LED-Kabelverlängerung |
| Alu-Profil 17 × 8 mm mit Diffusor, 1 m | 1 | 4–8 | [Amazon (Suche)](https://www.amazon.de/s?k=Aluprofil+LED+17x8+Diffusor) oder Baumarkt | bei AliExpress nur in teuren 2-m-Paketen; auf 150 mm sägen |
| Kabelbinder bis 5 mm breit | 2 | – | hat man meist | halten das Board auf `relay_tray` |

**Hinweis Licht:** Eine fertige 150-mm-Leiste mit 12 V, Vollspektrum und angelötetem Kabel gab es bei
AliExpress nicht als Einzelteil. Darum ein normaler 12-V-Streifen, zweireihig mit 240 LEDs pro Meter, in
Neutralweiß (4000 K) oder Kaltweiß (6000 K). Weißes Licht reicht für Kräuter und Salat. Der Händler nennt
keine Leistung; übliche Streifen dieser Art haben ca. 20 W/m, auf 150 mm also ca. 3 W (geschätzt). Das ist
halb so viel wie die geplanten 6 W: Lampe in die unterste Stufe stellen. Wer mehr Licht will, nimmt
einen hellen Streifen mit höherer Leistung (Angabe „W/m“ beachten). Der Streifen klebt im Alu-Profil, die
Klemme wird aufs abgeschnittene Ende gesteckt.

### Schon vorhanden oder wie in der normalen Liste

| Teil | Menge | Wo |
|---|---|---|
| Edelstahl-Behälter HENDI 806630, GN 1/6 | 1 | [Amazon](https://www.amazon.de/dp/B06Y27SG7J) |
| **Wasserstandsanzeiger** Leni Größe 12 cm (EAN 4004256260115) | 1 | [Amazon (Suche)](https://www.amazon.de/s?k=Leni+Wasserstandsanzeiger+12+cm); für GN 1/2 eine längere Größe (nicht geprüft) |
| M3-Schrauben: 8 × M3 × 10 mit Mutter, 4 × M3 × 8, 2 × M3 × 8 Senkkopf | – | wie [Einkaufsliste](einkaufsliste.md#3-3d-druck-und-schrauben) Pos. 15 |
| Filament (ABS, PETG oder ASA; kein PLA) | ca. 1 kg | wie Einkaufsliste Pos. 14 |
| Kokos-Quelltöpfe, Hydro-Dünger, Saatgut | – | wie Einkaufsliste Pos. 10 und 11 |

Luftsensor, DS18B20, Qwiic-Kabel, Schwimmerschalter, Steuerplatine und XIAO entfallen.

**Summe Elektronik (AliExpress, ohne Profil und Kabel):** ca. 15 €, mit Profil, Kabel und Klemmen ca. 25 bis 30 €.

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
- Das Board aus der Einkaufsliste ist laut Maßbild des Händlers 74 × 48 mm (nicht nachgemessen). Per
  OpenSCAD in Einbaulage geprüft: Es passt in alle GN-1/6-Module aller drei Stile und in GN 1/2 Riffel. Bei
  GN 1/2 Apple und Braun stößt es mittig aufgelegt an die Verstärkung der Schienennut, weil es 3 mm breiter
  ist als die bisher angenommenen 45 mm. Dort passt es nur, wenn es 2 mm zum Außendeckel hin über die
  Trägerplatte übersteht und 10 bis 11 mm vom vorderen Ende der Platte beginnt; Luft zur Wand dann nur ca.
  0,6 mm. Erst am echten Board nachmessen. Allgemein passt ein Board bis 45 × 90 × 24 mm in alle Module.
- Maße der DC-Buchse mit Schraubklemme (der Händler nennt keine).
- Durchmesser des Leni-Anzeigers (ca. 18 mm) und die passende Größe für GN 1/2.
- Die Firmware ist für das Board kompiliert, aber nicht auf echter Hardware getestet.
