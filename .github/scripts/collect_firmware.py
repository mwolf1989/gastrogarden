"""Sammelt die gebaute Firmware ein und baut eine Komplett-Datei zum Aufspielen.

Aufruf (im Ordner firmware/):  python collect_firmware.py <env> <zielordner>

Ergebnis im Zielordner:
  gastrogarden-<env>-komplett.bin  alles in einer Datei, an Adresse 0x0 schreiben
  firmware.bin                     nur die App (Updates über USB, Adresse 0x10000)
  bootloader.bin, partitions.bin, boot_app0.bin
  ANLEITUNG.txt
"""
import glob
import os
import shutil
import subprocess
import sys

CHIPS = {"gn16": "esp32c3", "gn12": "esp32c3", "lite16": "esp32", "lite12": "esp32", "gn11": "esp32s3"}
# Der klassische ESP32 erwartet den Bootloader bei 0x1000, C3 und S3 bei 0x0
BOOT_AT = {"esp32": "0x1000"}

env, out = sys.argv[1], sys.argv[2]
chip = CHIPS[env]
build = os.path.join(".pio", "build", env)
os.makedirs(out, exist_ok=True)

for name in ("firmware.bin", "bootloader.bin", "partitions.bin"):
    shutil.copy(os.path.join(build, name), out)

pio_home = os.path.expanduser("~/.platformio/packages")
boot_app0 = sorted(glob.glob(os.path.join(pio_home, "framework-arduinoespressif32*", "tools", "partitions", "boot_app0.bin")))
if not boot_app0:
    sys.exit("boot_app0.bin nicht gefunden")
shutil.copy(boot_app0[0], out)

merged = f"gastrogarden-{env}-komplett.bin"
subprocess.run(
    [sys.executable, "-m", "esptool", "--chip", chip, "merge_bin", "-o", os.path.join(out, merged),
     BOOT_AT.get(chip, "0x0"), os.path.join(out, "bootloader.bin"),
     "0x8000", os.path.join(out, "partitions.bin"),
     "0xe000", os.path.join(out, "boot_app0.bin"),
     "0x10000", os.path.join(out, "firmware.bin")],
    check=True,
)

sha = os.environ.get("GITHUB_SHA", "lokal")[:7]
if chip == "esp32":  # Lite: Relaisboard ohne USB, Flashen ueber USB-Seriell-Adapter
    connect_de = ("USB-Seriell-Adapter (3,3 V) mit Steckkabeln an GND, TX->RX, RX->TX des Boards;\n"
                  "     das Board bekommt Strom ueber 5 V vom Adapter oder sein 12-V-Netzteil.\n"
                  "     Taste IO0 halten, Strom anlegen (oder EN kurz druecken), IO0 loslassen.")
    connect_en = ("USB-to-serial adapter (3.3 V) with jumper wires to the board's GND, TX->RX, RX->TX;\n"
                  "     power the board from the adapter's 5 V or its 12 V supply.\n"
                  "     Hold IO0, apply power (or tap EN), release IO0.")
else:
    connect_de = "Board per USB-C anschliessen."
    connect_en = "Connect the board via USB-C."
with open(os.path.join(out, "ANLEITUNG.txt"), "w", encoding="utf-8") as f:
    f.write(f"""Gastrogarden Firmware, Variante {env} ({chip}), Commit {sha}
Automatisch gebaut auf GitHub. Kompiliert heisst nicht auf Hardware getestet.

Aufspielen ohne eigene Toolchain (Chrome oder Edge am Computer):
  1. {connect_de}
  2. https://espressif.github.io/esptool-js/ oeffnen, "Connect", Board waehlen.
  3. Datei {merged} an Adresse 0x0 eintragen, "Program".
  Klappt die Verbindung nicht: BOOT-Taste halten, RESET kurz druecken, BOOT loslassen.

Mit esptool auf der Kommandozeile:
  esptool --chip {chip} write_flash 0x0 {merged}

---
Gastrogarden firmware, variant {env} ({chip}), commit {sha}
Built automatically on GitHub. Compiled does not mean tested on hardware.

Flash without a toolchain (Chrome or Edge on a computer):
  1. {connect_en}
  2. Open https://espressif.github.io/esptool-js/, click "Connect", pick the board.
  3. Add {merged} at address 0x0, click "Program".
  If it does not connect: hold BOOT, tap RESET, release BOOT.

With esptool on the command line:
  esptool --chip {chip} write_flash 0x0 {merged}
""")
print("\n".join(sorted(os.listdir(out))))
