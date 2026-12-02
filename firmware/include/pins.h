#pragma once
// Pinbelegung und Ausstattung je Hardware-Variante.
// Quelle: Hardware-Dokument "Smart Garden – Hardware Lampen & Sensoren".
// Die Variante wählt platformio.ini per -DBOARD_GN16 bzw. -DBOARD_GN11.

#if defined(BOARD_GN16)
// ===== Aktuelle Version: HENDI GN 1/6, Kratky, Steuerplatine mit Seeed XIAO ESP32C3 =====
// XIAO-Pins: D0 = GPIO2, D1..D5 = GPIO3..7, D8/D9/D10 = GPIO8/9/10. GPIO0/1 sind nicht herausgeführt,
// USB-C nutzt GPIO18/19.
#define HW_NAME            "gn16-c3"
#define LIGHT_CHANNELS     1
#define PIN_LIGHT_CH0      7      // D5, MOSFET AO3400A/IRLB8721 -> 12-V-LED-Leiste ~6 W
#define HAS_PUMP           0
#define HAS_FAN            0
#define PIN_I2C_SDA        5      // D3, Qwiic-Buchse: SHT40 0x44 oder AHT20 0x38
#define PIN_I2C_SCL        6      // D4
#define PIN_ONEWIRE        4      // D2, DS18B20, 4,7 kΩ Pullup
#define PIN_FLOAT_EMPTY    3      // D1, Schwimmer "Wasser leer", interner Pullup, Schalter gegen GND
#define PIN_STATUS_LED     8      // D8, grüne LED auf der Steuerplatine, aktiv LOW (10-kΩ-Pullup hält GPIO8 beim Booten HIGH)
#define STATUS_LED_ACTIVE  LOW
#define PIN_BUTTON         9      // D9, BOOT-Taster auf dem XIAO
// Reserve: GPIO10/D10 = zweiter MOSFET-Ausgang (Mini-Pumpe/Lüfter), GPIO2/D0 analog (Bodenfeuchte)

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
