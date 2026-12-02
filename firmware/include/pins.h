#pragma once
// Pinbelegung und Ausstattung je Hardware-Variante.
// Quelle: Hardware-Dokument "Smart Garden – Hardware Lampen & Sensoren".
// Die Variante wählt platformio.ini per -DBOARD_GN16 bzw. -DBOARD_GN11.

#if defined(BOARD_GN16)
// ===== Aktuelle Version: HENDI GN 1/6, Kratky, ESP32-C3 Super Mini =====
// meidet Strapping-Pins 2, 8, 9 (als Ausgang/Eingang) sowie USB auf 18/19
#define HW_NAME            "gn16-c3"
#define LIGHT_CHANNELS     1
#define PIN_LIGHT_CH0      7      // MOSFET AO3400A/IRLB8721 -> 12-V-LED-Leiste ~6 W
#define HAS_PUMP           0
#define HAS_FAN            0
#define PIN_I2C_SDA        5      // AHT20 0x38 oder SHT40 0x44
#define PIN_I2C_SCL        6
#define PIN_ONEWIRE        4      // DS18B20, 4,7 kΩ Pullup
#define PIN_FLOAT_EMPTY    3      // Schwimmer "Wasser leer", interner Pullup, Schalter gegen GND
#define PIN_STATUS_LED     8      // Status-LED auf der Steuerplatine (Super Mini: auf dem Board), aktiv LOW
#define STATUS_LED_ACTIVE  LOW
#define PIN_BUTTON         9      // BOOT-Taster
// Reserve: GPIO10 (z. B. Luftpumpe/Lüfter), GPIO2 analog (Bodenfeuchte; GPIO0/1 fehlen am XIAO ESP32C3)

#elif defined(BOARD_GN11)
// ===== Referenz: große Version GN 1/1, ESP32-S3-DevKitC-1 =====
#define HW_NAME            "gn11-s3"
#define LIGHT_CHANNELS     2
#define PIN_LIGHT_CH0      13     // Weiß (Vollspektrum)
#define PIN_LIGHT_CH1      14     // Tiefrot 660 nm
#define HAS_PUMP           1
#define PIN_PUMP           15
#define HAS_FAN            1
#define PIN_FAN            16
#define PIN_I2C_SDA        8
#define PIN_I2C_SCL        9
#define PIN_ONEWIRE        10
#define PIN_FLOAT_EMPTY    11     // Schwimmer min.
#define PIN_STATUS_LED     48
#define STATUS_LED_ACTIVE  HIGH
#define PIN_BUTTON         0

#else
#error "Hardware-Variante fehlt: -DBOARD_GN16 oder -DBOARD_GN11 setzen"
#endif

// Pegel des Schwimmers, wenn der Tank LEER ist. Hängt von der Einbaulage ab:
// Schwimmer unten = Kontakt geschlossen = LOW. Beim ersten Test prüfen und ggf. auf HIGH ändern.
#ifndef FLOAT_EMPTY_LEVEL
#define FLOAT_EMPTY_LEVEL  LOW
#endif

#define LIGHT_PWM_FREQ     1000   // 1 kHz laut Hardware-Dokument
#define LIGHT_PWM_BITS     12
