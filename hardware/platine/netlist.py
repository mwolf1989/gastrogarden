"""Netzliste der GastroGarden-Steuerplatine (einzige Quelle für Bauteile und Verbindungen).

build_pcb.py baut daraus die Platine, export_bom.py die Bestelldateien.
LCSC-Nummern sind für JLCPCB, am 2026-12-02 auf lcsc.com geprüft (Lagerbestand ändert sich).
F1 seit der großen Variante (GN 1/2 mit Pumpe) 2 A statt 1,1 A, gleiche Bauform 1206; im JLCPCB-Teilekatalog
am 2026-12-02 geprüft (C22374899, rund 108.000 auf Lager).
"""

# ref: (Wert, Footprint, LCSC, {Pad: Netz})
PARTS = {
    # --- Versorgung -------------------------------------------------------
    "J1": ("DC-005-5A-2.0 (5,5/2,1 mm, 12 V)", "Connector_BarrelJack:BarrelJack_Horizontal", "C381116",
           {"1": "VIN_12", "2": "GND", "3": "GND"}),
    "F1": ("1206L200/16NR (PTC 2 A, 16 V)", "Fuse:Fuse_1206_3216Metric", "C22374899", {"1": "VIN_12", "2": "V12_F"}),
    "D1": ("SS34", "Diode_SMD:D_SMA", "C8678", {"1": "VSYS", "2": "V12_F"}),  # 1 = Kathode, Verpolschutz
    # 5-V-Regler im 78xx-Format (1 = Eingang, 2 = GND, 3 = Ausgang). Bestueckt wird ein Schaltregler-Modul
    # K7805-1000R3; ein LM7805 passt auf dieselben Loecher, wird aber warm und ist mit ca. 20 mm zu hoch.
    "U2": ("K7805-1000R3 (5 V, 1 A, 78xx-Bauform)", "Package_TO_SOT_THT:TO-220-3_Vertical", "C2992391",
           {"1": "VSYS", "2": "GND", "3": "V5_REG"}),
    "C1": ("10uF 25V", "Capacitor_SMD:C_0805_2012Metric", "C15850", {"1": "VSYS", "2": "GND"}),
    "C4": ("22uF", "Capacitor_SMD:C_0805_2012Metric", "C45783", {"1": "V5_REG", "2": "GND"}),
    # Diode zum 5-V-Pin des XIAO: steckt dort zusaetzlich USB, speist USB nicht in den Regler zurueck
    "D3": ("B5819W", "Diode_SMD:D_SOD-123", "C8598", {"1": "+5V", "2": "V5_REG"}),
    # --- ESP32-C3: Seeed Studio XIAO ESP32C3 (vorgeloetete Stiftleisten), aufgesteckt -------------
    # Draufsicht, USB-C zur Oberkante: J8 links = D0..D6, J9 rechts = 5V, GND, 3V3, D10, D9, D8, D7
    "J8": ("XIAO links (D0-D6)", "Connector_PinSocket_2.54mm:PinSocket_1x07_P2.54mm_Vertical", "C2932672",
           {"2": "FLOAT", "3": "ONEWIRE", "4": "SDA", "5": "SCL", "6": "LED_PWM"}),  # GPIO3,4,5,6,7
    "J9": ("XIAO rechts (5V-D7)", "Connector_PinSocket_2.54mm:PinSocket_1x07_P2.54mm_Vertical", "C2932672",
           {"1": "+5V", "2": "GND", "3": "+3V3", "4": "OUT_PWM", "6": "STATUS"}),  # GPIO10, GPIO8
    # Status-LED aktiv low an GPIO8 (GPIO8 muss beim Booten high sein)
    "R3": ("1k", "Resistor_SMD:R_0603_1608Metric", "C21190", {"1": "+3V3", "2": "LED_A"}),
    "LED1": ("KT-0603G gruen", "LED_SMD:LED_0603_1608Metric", "C12624", {"1": "STATUS", "2": "LED_A"}),
    "R4": ("10k", "Resistor_SMD:R_0603_1608Metric", "C25804", {"1": "+3V3", "2": "STATUS"}),
    # --- LED-Ausgang (GPIO7) ----------------------------------------------
    "R6": ("100", "Resistor_SMD:R_0603_1608Metric", "C22775", {"1": "LED_PWM", "2": "Q1_G"}),
    "R7": ("10k", "Resistor_SMD:R_0603_1608Metric", "C25804", {"1": "Q1_G", "2": "GND"}),
    "Q1": ("AO3400A", "Package_TO_SOT_SMD:SOT-23", "C20917", {"1": "Q1_G", "2": "GND", "3": "LED_N"}),
    "J3": ("LED 12 V", "TerminalBlock_Phoenix:TerminalBlock_Phoenix_PT-1,5-2-3.5-H_1x02_P3.50mm_Horizontal",
           "C474892", {"1": "VSYS", "2": "LED_N"}),
    # --- Reserve-Ausgang (GPIO10: Mini-Pumpe oder Luefter) -----------------
    "R8": ("100", "Resistor_SMD:R_0603_1608Metric", "C22775", {"1": "OUT_PWM", "2": "Q2_G"}),
    "R9": ("10k", "Resistor_SMD:R_0603_1608Metric", "C25804", {"1": "Q2_G", "2": "GND"}),
    "Q2": ("AO3400A", "Package_TO_SOT_SMD:SOT-23", "C20917", {"1": "Q2_G", "2": "GND", "3": "OUT_N"}),
    "D4": ("B5819W", "Diode_SMD:D_SOD-123", "C8598", {"1": "VSYS", "2": "OUT_N"}),
    "J4": ("Reserve 12 V", "TerminalBlock_Phoenix:TerminalBlock_Phoenix_PT-1,5-2-3.5-H_1x02_P3.50mm_Horizontal",
           "C474892", {"1": "VSYS", "2": "OUT_N"}),
    # --- Sensoren ---------------------------------------------------------
    "R10": ("4,7k", "Resistor_SMD:R_0603_1608Metric", "C23162", {"1": "+3V3", "2": "ONEWIRE"}),
    "J5": ("DS18B20", "TerminalBlock_Phoenix:TerminalBlock_Phoenix_PT-1,5-3-3.5-H_1x03_P3.50mm_Horizontal",
           "C474893", {"1": "+3V3", "2": "ONEWIRE", "3": "GND"}),
    "R11": ("10k", "Resistor_SMD:R_0603_1608Metric", "C25804", {"1": "+3V3", "2": "FLOAT"}),
    "C9": ("100nF", "Capacitor_SMD:C_0603_1608Metric", "C14663", {"1": "FLOAT", "2": "GND"}),
    "J6": ("Schwimmer", "TerminalBlock_Phoenix:TerminalBlock_Phoenix_PT-1,5-2-3.5-H_1x02_P3.50mm_Horizontal",
           "C474892", {"1": "FLOAT", "2": "GND"}),
    "R12": ("4,7k", "Resistor_SMD:R_0603_1608Metric", "C23162", {"1": "+3V3", "2": "SDA"}),
    "R13": ("4,7k", "Resistor_SMD:R_0603_1608Metric", "C23162", {"1": "+3V3", "2": "SCL"}),
    "J7": ("Qwiic", "Connector_JST:JST_SH_SM04B-SRSS-TB_1x04-1MP_P1.00mm_Horizontal", "C160404",
           {"1": "GND", "2": "+3V3", "3": "SDA", "4": "SCL"}),
    # --- Befestigung --------------------------------------------------------
    "H1": ("M3", "MountingHole:MountingHole_3.2mm_M3", "", {}),
    "H2": ("M3", "MountingHole:MountingHole_3.2mm_M3", "", {}),
    "H3": ("M3", "MountingHole:MountingHole_3.2mm_M3", "", {}),
    "H4": ("M3", "MountingHole:MountingHole_3.2mm_M3", "", {}),
}

POWER_NETS = {"VIN_12", "V12_F", "VSYS", "V5_REG", "+5V", "+3V3", "GND", "LED_N", "OUT_N"}
