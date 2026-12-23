#pragma once
// Pinbelegung und Ausstattung je Hardware-Variante.
// Quelle: Hardware-Dokument "Smart Garden – Hardware Lampen & Sensoren".
// Die Variante wählt platformio.ini per -DBOARD_GN16, -DBOARD_GN12, -DBOARD_LITE16, -DBOARD_LITE12 bzw. -DBOARD_GN11.

#if defined(BOARD_GN16)
// ===== Aktuelle Version: HENDI GN 1/6, Kratky, Steuerplatine mit Seeed XIAO ESP32C3 =====
// XIAO-Pins: D0 = GPIO2, D1..D5 = GPIO3..7, D8/D9/D10 = GPIO8/9/10. GPIO0/1 sind nicht herausgeführt,
// USB-C nutzt GPIO18/19.
#define HW_NAME            "gn16-c3"
#define LIGHT_CHANNELS     1
#define PIN_LIGHT_CH0      7      // D5, MOSFET AO3400A/IRLB8721 -> 2 LED-Leisten 12 V parallel an J3, zusammen ~12 W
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

#elif defined(BOARD_GN12)
// ===== Große Version: GN 1/2, 150 mm, mit Pumpe (Tropfbewässerung), gleiche Steuerplatine wie GN 1/6 =====
// Die Platine ist dieselbe; nur der Reserve-Ausgang J4 (GPIO10, MOSFET + Freilaufdiode) treibt die Pumpe.
#define HW_NAME            "gn12-c3"
#define LIGHT_CHANNELS     1
#define PIN_LIGHT_CH0      7      // D5, MOSFET -> 2 LED-Leisten 12 V parallel an J3, zusammen ~12 W
#define HAS_PUMP           1
#define PIN_PUMP           10     // D10, Klemme J4: 12-V-Tauchpumpe bürstenlos ~3-4 W, nur an/aus
#define HAS_FAN            0
#define PIN_I2C_SDA        5
#define PIN_I2C_SCL        6
#define PIN_ONEWIRE        4
#define PIN_FLOAT_EMPTY    3      // Schwimmer "Wasser leer", sitzt tief (Halter float_stalk), schützt die Pumpe vor Trockenlauf
#define PIN_STATUS_LED     8
#define STATUS_LED_ACTIVE  LOW
#define PIN_BUTTON         9
// Pumpe tröpfelt über den Verteiler auf jeden Pflanzkorb: alle 60 min für 15 s, nur tagsüber (nachts Ruhe)
#define PUMP_DEFAULT_INTERVAL_MIN 60
#define PUMP_DEFAULT_DURATION_S   15
#define PUMP_DEFAULT_DAY_ONLY     true

#elif defined(BOARD_LITE16) || defined(BOARD_LITE12)
// ===== Lite: fertiges ESP32-Relaisboard statt eigener Platine, ohne Sensoren, Licht nur nach Zeit =====
// Board: ESP32-WROOM mit 2 Relais und 12-V-Eingang, z. B. LC Technology "ESP32 Relay X2" (7-30 V bzw. 5-60 V).
// Pins laut ESPHome-Gerätedatenbank: Relais 1 (außen) GPIO16, Relais 2 GPIO17, Taster IO0, LED GPIO23.
// Relais schalten nur an/aus: kein Dimmen, Sonnenauf-/-untergang wird zu "an ab Beginn der Rampe".
#if defined(BOARD_LITE12)
#define HW_NAME            "lite12-esp32"
#define HAS_PUMP           1
#define PIN_PUMP           17     // Relais 2: 12-V-Pumpe der großen Version
#define PUMP_DEFAULT_INTERVAL_MIN 60
#define PUMP_DEFAULT_DURATION_S   15
#define PUMP_DEFAULT_DAY_ONLY     true
#else
#define HW_NAME            "lite16-esp32"
#define HAS_PUMP           0      // Relais 2 bleibt frei
#endif
#define LIGHT_CHANNELS     1
#define LIGHT_RELAY        1      // Licht über Relais: nur an/aus
#define PIN_LIGHT_CH0      16     // Relais 1: LED-Leiste 12 V
#define HAS_FAN            0
#define HAS_SENSORS        0      // kein Luft- und Wassertemperatursensor
// Schwimmer optional: Steckkabel an IO27 und GND der Stiftleiste. Ohne Schwimmer meldet der Eingang
// dank Pullup immer "Wasser ok"; dann gibt es auch keinen Trockenlaufschutz für die Pumpe.
#define PIN_FLOAT_EMPTY    27
#define PIN_STATUS_LED     23
#define STATUS_LED_ACTIVE  HIGH
#define PIN_BUTTON         0      // Taster IO0 auf dem Board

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
#error "Hardware-Variante fehlt: -DBOARD_GN16, -DBOARD_GN12, -DBOARD_LITE16, -DBOARD_LITE12 oder -DBOARD_GN11 setzen"
#endif

#ifndef HAS_SENSORS
#define HAS_SENSORS        1      // Luftsensor (I2C) und DS18B20 vorhanden
#endif
#ifndef LIGHT_RELAY
#define LIGHT_RELAY        0      // 0 = PWM über MOSFET (dimmbar)
#endif

// Standard-Pumpenplan (nur Varianten mit Pumpe nutzen ihn)
#ifndef PUMP_DEFAULT_INTERVAL_MIN
#define PUMP_DEFAULT_INTERVAL_MIN 60
#endif
#ifndef PUMP_DEFAULT_DURATION_S
#define PUMP_DEFAULT_DURATION_S   30
#endif
#ifndef PUMP_DEFAULT_DAY_ONLY
#define PUMP_DEFAULT_DAY_ONLY     false
#endif

// Pegel des Schwimmers, wenn der Tank LEER ist. Hängt von der Einbaulage ab:
// Schwimmer unten = Kontakt geschlossen = LOW. Beim ersten Test prüfen und ggf. auf HIGH ändern.
#ifndef FLOAT_EMPTY_LEVEL
#define FLOAT_EMPTY_LEVEL  LOW
#endif

#define LIGHT_PWM_FREQ     1000   // 1 kHz laut Hardware-Dokument
#define LIGHT_PWM_BITS     12
