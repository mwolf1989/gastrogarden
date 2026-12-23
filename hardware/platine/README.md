**Deutsch** · [English](README.en.md)

# Steuerplatine (fertig bestückt, ohne Löten)

**Status:** Die Elektrik ist durchgesehen (Dezember 2026). Die Bestelldateien liegen in `fertigung/`.

Die Platine wird bei JLCPCB fertig bestückt bestellt. Der ESP32 sitzt nicht fest darauf: Ein
Seeed Studio XIAO ESP32C3 mit vorgelöteten Stiftleisten (Seeed 102010633) wird in zwei Buchsenleisten
gesteckt. Netzteil, LED-Leiste und Sensoren werden nur eingesteckt oder in Schraubklemmen (3,5 mm) geklemmt.

![Platine](vorschau.png)

## Eckdaten

| | |
|---|---|
| Größe | 66 × 40 mm, 2 Lagen, 1,6 mm |
| Befestigung | 4 × M3, Lochabstand 59 × 33 mm (je 3,5 mm vom Rand) |
| Höhe | ca. 16 mm über der Platine mit aufgestecktem XIAO (Buchsenleisten 8,5 mm), sonst ca. 11 mm |
| Controller | Seeed Studio XIAO ESP32C3, aufgesteckt, USB-C zur linken Kante (`firmware/include/pins.h` gilt) |
| Antenne | Klebeantenne des XIAO am U.FL-Stecker, innen an den Kunststoffdeckel kleben, weg vom Edelstahl |
| Versorgung | 12 V über DC-Buchse 5,5/2,1 mm (Mitte +). 5 V für den XIAO aus einem Regler im 78xx-Format. Zum Flashen reicht USB-C am XIAO allein (dann ohne LED-Leistung) |
| Sicherung F1 | rückstellende PTC-Sicherung 2 A, 16 V (1206L200/16NR, LCSC C22374899), reicht für beide Versionen |
| 5-V-Regler | Platz für 78xx (1 = Eingang, 2 = GND, 3 = 5 V). Bestückt: Schaltregler-Modul K7805-1000R3 (LCSC C2992391), 10 mm hoch, bleibt kühl. Ein LM7805 passt auf dieselben Löcher, wird warm und ist ca. 20 mm hoch |

Anschlüsse:

| Bez. | Wo | Was | Pins |
|---|---|---|---|
| J1 | Unterkante links, ragt ca. 2 mm über | Netzteil 12 V | Mitte +12 V |
| XIAO | linke Kante | USB-C zum Flashen, steckt in J8/J9 | J9 oben: 5V, GND, 3V3, D10, D9, D8, D7; J8 unten: D0 bis D6 (Pin 1 jeweils links, am USB-C) |
| J3 | Unterkante | LED-Leisten 12 V, bis 2 parallel | 1 = +12 V, 2 = LED − (GPIO7) |
| J4 | Unterkante | Ausgang 12 V: Pumpe der großen Version GN 1/2, sonst Reserve (Lüfter) | 1 = +12 V, 2 = − (GPIO10) |
| J6 | Unterkante | Schwimmerschalter | 1 = Signal (GPIO3), 2 = GND |
| J7 | Unterkante | Qwiic/STEMMA QT, z. B. Adafruit SHT40 | GND, 3V3, SDA (GPIO5), SCL (GPIO6) |
| J5 | rechte Kante | DS18B20 | 1 = 3V3, 2 = Daten (GPIO4), 3 = GND |

Pin 1 ist bei den Klemmen an der Unterkante jeweils der linke, bei J5 der untere (eckiges Pad im Bild).

Reset- und BOOT-Taster sitzen auf dem XIAO. Die 3,3 V für die Sensoren kommen aus dem Regler des XIAO.
Zwischen 5-V-Regler und dem 5-V-Pin des XIAO liegt eine Schottky-Diode, damit beim gleichzeitigen Einstecken
von USB-C nichts zurückgespeist wird.

## Dateien

| Datei | Inhalt |
|---|---|
| `netlist.py` | Bauteile, LCSC-Nummern und alle Verbindungen (einzige Quelle) |
| `build_pcb.py` | baut `gastrogarden.kicad_pcb` aus der Netzliste und platziert die Bauteile |
| `route.py` | verlegt die Leiterbahnen mit Freerouting (mehrere Versuche, bester gewinnt), füllt die GND-Flächen, setzt GND-Vias, schreibt `drc.rpt` |
| `export_fertigung.py` | schreibt `fertigung/`: Gerber-ZIP, `bom.csv`, `cpl.csv` |
| `render.sh` | Vorschaubild |
| `gastrogarden.kicad_sch`, `schaltplan.pdf` | Schaltplan (A3), aus `netlist.py` erzeugt |
| `build_schematic.py` | schreibt den Schaltplan (Bauteile mit Netz-Labels, gruppiert nach Funktion) |
| `check_schematic.py` | vergleicht die Netzliste des Schaltplans mit `netlist.py`, Rückgabe 0 = gleich |

Neu bauen (KiCad 7, Freerouting 1.9.0, `xvfb-run`):

```sh
/usr/bin/python3 build_schematic.py && /usr/bin/python3 check_schematic.py
kicad-cli sch export pdf -o schaltplan.pdf gastrogarden.kicad_sch
/usr/bin/python3 build_pcb.py
/usr/bin/python3 route.py /pfad/zu/freerouting-1.9.0.jar
/usr/bin/python3 export_fertigung.py
```

Stand der Prüfung (`drc.rpt`): alle Verbindungen verlegt, keine Abstands- oder Bohrfehler.
Übrig sind nur Warnungen zum Bestückungsdruck (Beschriftung überlappt Pads oder Rand; JLCPCB schneidet das
automatisch weg).

## Bestellen bei JLCPCB

1. `fertigung/gerber_jlcpcb.zip` hochladen, 2 Lagen, 1,6 mm, Menge 5.
2. „PCB Assembly“ aktivieren, Top-Seite, Menge 2 oder 5.
3. `fertigung/bom.csv` und `fertigung/cpl.csv` hochladen.
4. In der Vorschau die Drehung jedes Bauteils prüfen (JLCPCB dreht manche Gehäuse anders als KiCad).
5. Für THT-Teile (DC-Buchse, Schraubklemmen, Buchsenleisten, 5-V-Modul) die THT-Bestückung mitbestellen.
6. Den XIAO ESP32C3 **in der vorgelöteten Version** getrennt kaufen (Seeed, Amazon, AliExpress) und aufstecken:
   USB-C zeigt zur linken Kante, so wie auf dem Bestückungsdruck.

## Hinweise

- **Sicherung F1 (seit der großen Version):** statt 1,1 A jetzt 2 A in derselben Bauform 1206, darum
  bleiben Platine und Bestückungsdatei gleich, nur Stückliste und Schaltplan haben den neuen Wert. Die große
  Version GN 1/2 zieht mit 2 LED-Leisten und Pumpe bis ca. 1,4 A, das hätte die alte Sicherung ausgelöst.
  Der neue Typ stand am 2. Dezember 2026 im JLCPCB-Teilekatalog mit rund 108.000 Stück auf Lager. Kurzschlüsse
  fängt weiter das Netzteil ab, die Sicherung schützt die Leiterbahnen. **Platinen mit 1,1-A-Sicherung:** Auch die
  kleine Version hat jetzt zwei LED-Leisten (ca. 1 A, mit XIAO ca. 1,1 A). Das liegt an der Grenze der alten Sicherung,
  sie könnte auslösen. Dort nur eine Leiste anschließen oder eine Platine mit 2-A-Sicherung nehmen.
- **LCSC-Nummern:** am 2. Dezember 2026 auf lcsc.com nachgeschlagen. Neu in dieser Version und an dem Tag auf
  Lager: K7805-1000R3 von YLPTEC (C2992391) und die Buchsenleisten KH-2.54FH-1X7P-H8.5 (C2932672). Der
  10-kΩ-Widerstand (C25804) war laut LCSC nicht auf Lager; JLCPCB hat ein eigenes Lager, also beim
  Hochladen der Stückliste prüfen und sonst einen gleichwertigen 0603-Widerstand wählen.
- **XIAO-Maße:** Reihenabstand 15,24 mm und Rastermaß 2,54 mm stammen aus Seeed-Angaben und dem Seeed-Forum,
  nicht aus einer Maßzeichnung. Der Abstand vom USB-Ende zum ersten Pin (hier 2,9 mm angenommen) bestimmt, wie
  weit das USB-C über die Kante ragt; am echten XIAO nachmessen lohnt sich fürs Gehäuse.
- **Footprints ohne exaktes Gegenstück:** DC-Buchse (DC-005, KiCad-Footprint `BarrelJack_Horizontal`) und die
  Schraubklemmen (KF350-3.5, KiCad-Footprint Phoenix PT 1,5) sind Standardmaße; in der JLCPCB-Vorschau die Lage
  der Pins kontrollieren.
- **Schaltplan:** [`schaltplan.pdf`](schaltplan.pdf) bzw. `gastrogarden.kicad_sch` zeigt dieselben Verbindungen wie die
  Platine (geprüft mit `check_schematic.py`). Die Bauteile sind über gleichnamige Netz-Labels verbunden, nicht über
  gezeichnete Leitungen. Die beiden XIAO-Buchsenleisten haben eigene Symbole mit den XIAO-Pinnamen, beim
  AO3400A steht das gleich belegte BSS138-Symbol, beim K7805 das gleich belegte L7805-Symbol. Ein ERC lief nicht, weil `kicad-cli` in KiCad 7 das noch nicht kann.
