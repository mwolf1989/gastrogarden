**Deutsch** · [English](shopping-list.md)

# Einkaufsliste: ein Garten GN 1/6

Alles, was man für einen Garten braucht, vom Behälter bis zum Saatgut. Gelötet wird nichts.
Wie alles zusammenkommt, steht in der [Aufbauanleitung](aufbauanleitung.md). Was für die große Version
GN 1/2 mit Pumpe anders ist, steht unter [Große Version](grosse-version.md#einkaufsliste-was-anders-ist).
Einfacher und ohne eigene Platine: die [Lite-Variante](lite.md) mit fertigem Relaisboard, Licht nur nach Zeit.

**Zu den Links:** Amazon und AliExpress ließen sich beim Erstellen der Liste nicht direkt aufrufen. Darum
stehen hier meist Suchlinks mit den passenden Suchbegriffen statt fester Produktseiten, und die Preise
sind Schätzungen, nicht nachgeschlagen. Feste Links gibt es nur dort, wo wir das Produkt schon kennen.
Wer ein gutes Angebot findet, trägt es gern hier ein.

Faustregel: AliExpress ist meist billiger, braucht aber 1 bis 3 Wochen. Amazon kommt in 1 bis 2 Tagen.

## 1. Elektronik

| # | Teil | Menge | ca. € | Worauf achten | Amazon | AliExpress |
|---|---|---|---|---|---|---|
| 1 | **Steuerplatine** (fertig bestückt) | 1 | 10–16 | bei JLCPCB, siehe unten | – | – |
| 1b | **Seeed Studio XIAO ESP32C3, vorgelötet** (Seeed 102010633) | 1 | 6–9 | Version **mit eingelöteten Stiftleisten** („Pre-Soldered“), sonst muss man löten; Klebeantenne liegt bei | [Suche](https://www.amazon.de/s?k=XIAO+ESP32C3+pre-soldered) | [Suche](https://de.aliexpress.com/w/wholesale-XIAO-ESP32C3-pre-soldered.html) |
| 2 | Steckernetzteil 12 V, 2 A | 1 | 7–10 | Stecker **5,5 × 2,1 mm**, Plus innen. 1,5 A reichen rechnerisch auch (Lampe ca. 1 A), 2 A haben mehr Reserve | [Suche](https://www.amazon.de/s?k=Netzteil+12V+2A+5.5x2.1) | [Suche](https://de.aliexpress.com/w/wholesale-12V-2A-power-adapter-5.5x2.1-EU.html) |
| 3 | LED-Leiste 12 V Vollspektrum, höchstens 150 mm lang, ca. 6 W | **2** gleiche | 10–20 | siehe Hinweis LED; dünnes Kabel, mind. 60 cm | [Suche](https://www.amazon.de/s?k=LED+Pflanzenlicht+Leiste+12V+Vollspektrum) | [Suche](https://de.aliexpress.com/w/wholesale-LM301H-12V-led-bar.html) |
| 4 | Alu-Profil 17 × 8 mm mit Diffusor | 2 × 150 mm | 3–8 | höchstens 17,4 mm breit. Ein Stück ab 0,5 m reicht für beide, mit der Säge kürzen | [Suche](https://www.amazon.de/s?k=Aluprofil+LED+17x8+Diffusor) | [Suche](https://de.aliexpress.com/w/wholesale-aluminum-led-profile-17x8.html) |
| 5 | Luftsensor SHT40 mit Qwiic/STEMMA-QT-Buchse | 1 | 2–8 | Original Adafruit 4885 ca. 6 € + Versand, Nachbau ab ca. 2 € | [Suche](https://www.amazon.de/s?k=SHT40+Qwiic) | [Suche](https://de.aliexpress.com/w/wholesale-SHT40-qwiic.html) |
| 6 | Qwiic-Kabel (JST-SH 1 mm, 4-polig, beidseitig Stecker), 200 bis 300 mm | 1 | 1–3 | liegt dem Sensor oft nicht bei; Sensor und Platine sitzen im selben Fach | [Suche](https://www.amazon.de/s?k=Qwiic+Kabel+JST+SH+4+pin) | [Suche](https://de.aliexpress.com/w/wholesale-qwiic-cable-jst-sh-4pin.html) |
| 7 | Wassertemperatursensor DS18B20 wasserdicht, 1 m, 3 Adern | 1 | 1–3 | Edelstahlhülse, offene Aderenden; im 5er-Pack am günstigsten | [Suche](https://www.amazon.de/s?k=DS18B20+wasserdicht+1m) | [Suche](https://de.aliexpress.com/w/wholesale-DS18B20-waterproof-1m.html) |
| 8 | Schwimmerschalter Kunststoff, M10-Gewinde, 2 Adern | 1 | 1–3 | senkrecht, Polypropylen, ca. 50–60 mm lang | [Suche](https://www.amazon.de/s?k=Schwimmerschalter+M10+Kunststoff) | [Suche](https://de.aliexpress.com/w/wholesale-float-switch-M10-PP.html) |

**Hinweis LED:** Zwei Leisten geben doppelt so viel Licht wie die bisher geplante eine: mit angenommenen 600 Lumen je Leiste
rechnerisch rund 19.000 statt 9.900 Lux an der Pflanzenspitze. Gemessen ist das nicht.
Beide hängen parallel an Klemme J3. Jede Leiste muss direkt an **12 V Gleichspannung** laufen (Konstantspannung, Vorwiderstände
schon drauf), denn die Platine dimmt sie nur per Schalter. Viele LM301H-Leisten auf AliExpress sind für
20 bis 48 V oder brauchen einen eigenen Treiber, die passen nicht. Im Angebot muss **„DC 12V"** als
Eingangsspannung stehen, und es sollte ein Kabel schon angelötet sein, damit man es nur in die
Schraubklemme stecken muss. Beide Kabel laufen durch einen Lampenarm und Pfosten und sollten
**mindestens 60 cm** lang sein; sind sie kürzer, verlängert man sie ohne Löten mit Verbindungsklemmen
(z. B. WAGO 221-412). An der engsten Stelle ist der Kanal 5,2 × 6,7 mm groß, dicke Kabel passen dort nicht zu zweit durch. Samsung LM301H ist ideal, aber nicht Pflicht: eine gute 12-V-Vollspektrum-Leiste
mit 5–6 W tut es für Kräuter auch.

**Alte Platinen** mit 1,1-A-Sicherung (vor dem 2. Dezember 2026 bestellt) könnten mit zwei Leisten auslösen, siehe
[`hardware/platine/README.md`](../hardware/platine/README.md#hinweise).

**Hinweis Steuerplatine:** Die Platine wird bei JLCPCB fertig bestückt bestellt (Bestelldateien in
[`hardware/platine/fertigung/`](../hardware/platine/fertigung/)). Der ESP32 ist nicht darauf, sondern wird als
XIAO ESP32C3 (Pos. 1b) aufgesteckt. Anleitung zum Bestellen:
[`hardware/platine/README.md`](../hardware/platine/README.md). JLCPCB fertigt mindestens 5 Platinen, davon
mindestens 2 bestückt. Mit Versand kostet das grob
60 bis 90 €, also 12 bis 18 € je Platine, wenn man sich die Bestellung teilt.

## 2. Behälter und Anzucht

| # | Teil | Menge | ca. € | Wo |
|---|---|---|---|---|
| 9 | Edelstahl-Gastronormbehälter **HENDI 806630, GN 1/6, 100 mm tief, 1,6 l** | 1 | 6–10 | [Amazon](https://www.amazon.de/dp/B06Y27SG7J), auch im Gastro-Fachhandel |
| 10 | Kokos-Quelltöpfe ⌀ 3,4 cm (z. B. Plantura) | 1 Pack | 5–8 | [Amazon](https://amzn.eu/d/09cLM0k4) |
| 11 | Flüssiger Hydro-Dünger, Einkomponenten, für Kräuter und Salat | 1 Flasche | 8–12 | [Suche Amazon](https://www.amazon.de/s?k=Hydroponik+D%C3%BCnger+fl%C3%BCssig+Einkomponenten), z. B. NPK 7-3-6 mit Spurenelementen |
| 12 | Spritze 5 ml ohne Nadel zum Abmessen | 1 | 1 | Apotheke |
| 13 | Messbecher | 1 | – | hat man meist |

Die App rechnet die Düngermenge aus der Dosis, die auf der Flasche steht. Eine Flasche reicht sehr lange,
weil der Garten nur 1,6 l fasst.

**Saatgut** (je nach Plan in der App, eine Tüte reicht für viele Durchgänge, je ca. 2–3 €):
Kresse, Basilikum, Pflücksalat, Rucola, Petersilie, Schnittlauch. Gibt es in jedem Baumarkt oder
Gartencenter, oder [bei Amazon](https://www.amazon.de/s?k=Kr%C3%A4uter+Saatgut+Set+Basilikum+Petersilie+Schnittlauch).

## 3. 3D-Druck und Schrauben

| # | Teil | Menge | ca. € | Worauf achten | Amazon | AliExpress |
|---|---|---|---|---|---|---|
| 14 | Filament **PETG** (oder ASA), 1,75 mm, 1 kg | 1 Rolle | 15–20 | auch ABS geht, **kein PLA**. Dunkle Farbe für den Deckel (lichtdicht gegen Algen) | [Suche](https://www.amazon.de/s?k=PETG+Filament+1.75+1kg+schwarz) | [Suche](https://de.aliexpress.com/w/wholesale-PETG-filament-1.75-1kg.html) |
| 15 | M3-Schrauben-Set (Edelstahl A2) | 1 | 8–12 | enthält **6 × M3 × 10 Senkkopf**, **5 × M3 × 8 Senkkopf** und 4 × M3 × 8 Zylinderkopf. Muttern braucht man nicht. Für die 6 langen halten Kunststoffschrauben 3 × 10 Senkkopf besser | [Suche](https://www.amazon.de/s?k=M3+Schrauben+Set+Edelstahl+Muttern) | [Suche](https://de.aliexpress.com/w/wholesale-M3-screw-nut-assortment-A2.html) |
| 16 | 4 Gummifüße, selbstklebend | 4 | 2 | ca. Ø 12 × 4 mm, gehören fest dazu (Mulden im Gehäuse) | [Suche](https://www.amazon.de/s?k=Gummif%C3%BC%C3%9Fe+selbstklebend) | – |

Alle Druckteile für GN 1/6 zusammen brauchen gerechnet 770 bis 835 g ABS je nach Stil, in PETG ca. 940 bis 1020 g. Eine
1-kg-Rolle PETG ist also sehr knapp oder reicht nicht ganz, mit Passtest und Fehldrucken lieber etwas Reserve einplanen. Wer den Deckel in Schwarz und den Rest in einer anderen
Farbe druckt, braucht zwei Rollen.

Schrauben je Garten (aus [`3d-druck/README.md`](../3d-druck/README.md)):

| Wofür | Schraube | Anzahl |
|---|---|---|
| Lampenarme, Pfosten und Gehäuse | M3 × 10 Senkkopf (DIN 965), besser Kunststoffschraube 3 × 10 | 6 |
| Lampenhaube an Arme | M3 × 8 Senkkopf (DIN 965), nicht länger | 2 |
| Steuerplatine | M3 × 8 | 4 |

Rückwand, Deckel und Abdeckung werden nur gesteckt. Die M10-Mutter für den Schwimmer liegt dem Schwimmerschalter bei.

## Summe (geschätzt)

| Bereich | ca. € |
|---|---|
| Elektronik ohne Platine (Pos. 2–8) | 25–55 |
| Steuerplatine (bei geteilter Bestellung) | 12–18 |
| Behälter, Quelltöpfe, Dünger, Saatgut (6 Sorten) | 30–50 |
| Filament und Schrauben | 25–35 |
| **Ein Garten, alles neu gekauft** | **ca. 90–155** |

Der größte Teil davon ist Verbrauchsmaterial, das für viele Gärten reicht (Filament-Rolle, Schrauben-Set,
Dünger, Saatgut). Nur Elektronik, Platine und Behälter kosten zusammen ca. 45 bis 85 €. Bei AliExpress lohnt es sich,
Sensoren und Schwimmer gleich im 5er-Pack zu nehmen, wenn mehrere Gärten gebaut werden.

## Bis die Platine da ist

Wer jetzt schon testen will, ohne zu löten: ein ESP32-C3-Board **mit fertig eingelöteten Stiftleisten**
(am besten gleich der XIAO ESP32C3 aus Pos. 1b, der später auf die Platine kommt)
auf einem Schraubklemmen-Adapterboard, verbunden mit Dupont-Kabeln, dazu ein MOSFET-Modul mit
Schraubklemmen für die LED (es muss mit 3,3 V schalten, z. B. AOD4184- oder AO3400-Modul, **nicht** IRF520)
und ein 12-V-auf-5-V-Wandler mit USB-Ausgang. Das ist größer und passt nicht ins Technikfach, reicht aber
für erste Versuche. Pinbelegung siehe [`hardware/README.md`](../hardware/README.md).
