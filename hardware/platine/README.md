# Steuerplatine (fertig bestückt, ohne Löten)

**Status: erster Entwurf, noch nicht gefertigt.** Vor der ersten Bestellung sollte jemand mit
Elektronik-Erfahrung den Entwurf prüfen (siehe „Vor dem Bestellen prüfen“).

Die Platine wird bei JLCPCB fertig bestückt bestellt. Netzteil, LED-Leiste und Sensoren werden nur
eingesteckt oder in Schraubklemmen (3,5 mm) geklemmt.

![Platine](vorschau.png)

## Eckdaten

| | |
|---|---|
| Größe | 66 × 40 mm, 2 Lagen, 1,6 mm |
| Befestigung | 4 × M3, Lochabstand 59 × 33 mm (je 3,5 mm vom Rand) |
| Höhe | ca. 15 mm über der Platine (DC-Buchse, Schraubklemmen) |
| Antenne | Das Funkmodul ragt mit der Antenne 6,2 mm über die Oberkante. Dort kein Metall und keine Wand dicht davor. |
| Versorgung | 12 V über DC-Buchse 5,5/2,1 mm (Mitte +), alternativ 5 V über USB-C (dann ohne LED-Leistung) |
| Controller | ESP32-C3-WROOM-02 (gleiche GPIOs wie bisher, `firmware/include/pins.h` gilt) |

Anschlüsse:

| Bez. | Wo | Was | Pins |
|---|---|---|---|
| J1 | linke Kante unten | Netzteil 12 V | Mitte +12 V |
| J2 | linke Kante oben | USB-C zum Flashen | – |
| J3 | Unterkante | LED-Leiste 12 V | 1 = +12 V, 2 = LED − (GPIO7) |
| J4 | Unterkante | Reserve-Ausgang 12 V (Mini-Pumpe, Lüfter) | 1 = +12 V, 2 = − (GPIO10) |
| J6 | Unterkante | Schwimmerschalter | 1 = Signal (GPIO3), 2 = GND |
| J7 | Unterkante | Qwiic/STEMMA QT, z. B. Adafruit SHT40 | GND, 3V3, SDA (GPIO5), SCL (GPIO6) |
| J5 | rechte Kante | DS18B20 | 1 = 3V3, 2 = Daten (GPIO4), 3 = GND |
| SW1 / SW2 | Oberkante | BOOT / RESET | – |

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
automatisch weg). Die D+/D−-Kontakte am USB-C sind in `build_pcb.py` von Hand vorverlegt, weil Freerouting
zwischen den 0,5-mm-Pads keinen Weg findet.

## Bestellen bei JLCPCB

1. `fertigung/gerber_jlcpcb.zip` hochladen, 2 Lagen, 1,6 mm, Menge 5.
2. „PCB Assembly“ aktivieren, Top-Seite, Menge 2 oder 5.
3. `fertigung/bom.csv` und `fertigung/cpl.csv` hochladen.
4. In der Vorschau die Drehung jedes Bauteils prüfen (JLCPCB dreht manche Gehäuse anders als KiCad).
5. Für THT-Teile (DC-Buchse, Schraubklemmen) die THT-Bestückung mitbestellen.

## Vor dem Bestellen prüfen

- **LCSC-Nummern:** alle am 2. Dezember 2026 auf lcsc.com nachgeschlagen, Hersteller-Teilenummer und Gehäuse
  passen. Laut LCSC waren an dem Tag **AP63203WU-7 (C780769)** und der **10-kΩ-Widerstand (C25804)** nicht auf
  Lager. JLCPCB hat ein eigenes Lager, also beim Hochladen der Stückliste prüfen und sonst einen gleichwertigen
  Ersatz wählen (beim Regler mit gleichem Gehäuse TSOT-23-6 und gleicher Pinbelegung).
- **Footprints ohne exaktes Gegenstück:** DC-Buchse (DC-005, KiCad-Footprint `BarrelJack_Horizontal`) und die
  Schraubklemmen (KF350-3.5, KiCad-Footprint Phoenix PT 1,5) sind Standardmaße; in der JLCPCB-Vorschau die Lage
  der Pins kontrollieren.
- **Schaltregler AP63203:** Spule und Kondensatoren mit dem Datenblatt abgleichen. Die Leiterbahnführung
  um Regler und Spule ist automatisch entstanden und nicht auf kurze Schaltschleifen optimiert.
- **USB-Leitungen:** D+ und D− sind nicht als Differenzpaar verlegt. Für USB 2.0 Full Speed (12 Mbit/s,
  reicht zum Flashen) ist das bei den kurzen Wegen in der Regel unkritisch.
- **Schaltplan:** [`schaltplan.pdf`](schaltplan.pdf) bzw. `gastrogarden.kicad_sch` zeigt dieselben Verbindungen wie die
  Platine (geprüft mit `check_schematic.py`). Die Bauteile sind über gleichnamige Netz-Labels verbunden, nicht über
  gezeichnete Leitungen. Das ESP32-C3-WROOM-02 hat ein eigenes Symbol (Pinnummern wie der KiCad-Footprint), beim
  AO3400A steht das gleich belegte BSS138-Symbol. Ein ERC lief nicht, weil `kicad-cli` in KiCad 7 das noch nicht kann.
