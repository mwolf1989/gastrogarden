"""Netzliste der GastroGarden-Steuerplatine (einzige Quelle für Bauteile und Verbindungen).

build_pcb.py baut daraus die Platine, export_bom.py die Bestelldateien.
LCSC-Nummern sind für JLCPCB, am 2026-12-02 auf lcsc.com geprüft (Lagerbestand ändert sich).
"""

# ref: (Wert, Footprint, LCSC, {Pad: Netz})
PARTS = {
    # --- Versorgung -------------------------------------------------------
    "J1": ("DC-005-5A-2.0 (5,5/2,1 mm, 12 V)", "Connector_BarrelJack:BarrelJack_Horizontal", "C381116",
           {"1": "VIN_12", "2": "GND", "3": "GND"}),
    "F1": ("1206L110/16WR (PTC 1,1 A, 16 V)", "Fuse:Fuse_1206_3216Metric", "C3761685", {"1": "VIN_12", "2": "V12_F"}),
    "D1": ("SS34", "Diode_SMD:D_SMA", "C8678", {"1": "VSYS", "2": "V12_F"}),  # 1 = Kathode
    "D3": ("B5819W", "Diode_SMD:D_SOD-123", "C8598", {"1": "VSYS", "2": "VBUS"}),
    "U2": ("AP63203WU-7", "Package_TO_SOT_SMD:TSOT-23-6", "C780769",
           {"1": "+3V3", "2": "VSYS", "3": "VSYS", "4": "GND", "5": "SW", "6": "BST"}),
    "C1": ("10uF 25V", "Capacitor_SMD:C_0805_2012Metric", "C15850", {"1": "VSYS", "2": "GND"}),
    "C2": ("10uF 25V", "Capacitor_SMD:C_0805_2012Metric", "C15850", {"1": "VSYS", "2": "GND"}),
    "C3": ("100nF", "Capacitor_SMD:C_0603_1608Metric", "C14663", {"1": "BST", "2": "SW"}),
    "L1": ("FNR4030S4R7MT (4,7uH, 2,3 A)", "Inductor_SMD:L_Changjiang_FNR4030S", "C167874", {"1": "SW", "2": "+3V3"}),
    "C4": ("22uF", "Capacitor_SMD:C_0805_2012Metric", "C45783", {"1": "+3V3", "2": "GND"}),
    "C5": ("22uF", "Capacitor_SMD:C_0805_2012Metric", "C45783", {"1": "+3V3", "2": "GND"}),
    # --- USB-C (Flashen, Versorgung ohne Netzteil) -------------------------
    "J2": ("USB-C", "Connector_USB:USB_C_Receptacle_HRO_TYPE-C-31-M-12", "C165948",
           {"A4": "VBUS", "A9": "VBUS", "B4": "VBUS", "B9": "VBUS",
            "A1": "GND", "A12": "GND", "B1": "GND", "B12": "GND", "S1": "GND",
            "A5": "CC1", "B5": "CC2", "A6": "USB_DP", "B6": "USB_DP", "A7": "USB_DN", "B7": "USB_DN"}),
    "R14": ("5,1k", "Resistor_SMD:R_0603_1608Metric", "C23186", {"1": "CC1", "2": "GND"}),
    "R15": ("5,1k", "Resistor_SMD:R_0603_1608Metric", "C23186", {"1": "CC2", "2": "GND"}),
    # --- ESP32-C3 ---------------------------------------------------------
    "U1": ("ESP32-C3-WROOM-02-N4", "RF_Module:ESP32-C3-WROOM-02", "C2934560",
           {"1": "+3V3", "2": "EN", "3": "ONEWIRE", "4": "SDA", "5": "SCL", "6": "LED_PWM",
            "7": "STATUS", "8": "BOOT", "9": "GND", "10": "OUT_PWM", "13": "USB_DN", "14": "USB_DP",
            "15": "FLOAT", "16": "IO2", "19": "GND"}),
    "C6": ("100nF", "Capacitor_SMD:C_0603_1608Metric", "C14663", {"1": "+3V3", "2": "GND"}),
    "C7": ("10uF", "Capacitor_SMD:C_0805_2012Metric", "C15850", {"1": "+3V3", "2": "GND"}),
    "R1": ("10k", "Resistor_SMD:R_0603_1608Metric", "C25804", {"1": "+3V3", "2": "EN"}),
    "C8": ("1uF", "Capacitor_SMD:C_0603_1608Metric", "C15849", {"1": "EN", "2": "GND"}),
    "SW2": ("RESET TS-1187A", "Button_Switch_SMD:SW_Push_1P1T_XKB_TS-1187A", "C318884", {"1": "EN", "2": "GND"}),
    "R2": ("10k", "Resistor_SMD:R_0603_1608Metric", "C25804", {"1": "+3V3", "2": "BOOT"}),
    "SW1": ("BOOT TS-1187A", "Button_Switch_SMD:SW_Push_1P1T_XKB_TS-1187A", "C318884", {"1": "BOOT", "2": "GND"}),
    "R5": ("10k", "Resistor_SMD:R_0603_1608Metric", "C25804", {"1": "+3V3", "2": "IO2"}),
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

POWER_NETS = {"VIN_12", "V12_F", "VSYS", "+3V3", "GND", "SW", "LED_N", "OUT_N"}
