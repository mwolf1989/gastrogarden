#pragma once
// Dauerhaft gespeicherte Einstellungen (NVS). Aufgeteilt wie im BLE-Protokoll:
// "Schedule" (Zeitpläne, Grenzwerte) und "Settings" (Gerät, WLAN, MQTT).
#include <Arduino.h>
#include <ArduinoJson.h>
#include "garden_logic.h"
#include "pins.h"

struct Schedule {
  garden::LightSchedule light;                    // on/off/sunrise_min
  uint8_t brightnessPct = 80;                     // Gesamthelligkeit im Tagbetrieb
  #if LIGHT_CHANNELS == 1
  uint8_t channelsPct[1] = {100};
#else
  uint8_t channelsPct[LIGHT_CHANNELS] = {100, 60};  // Mischung der Kanäle (weiß, rot)
#endif
  garden::PumpSchedule pump{true, PUMP_DEFAULT_INTERVAL_MIN, PUMP_DEFAULT_DURATION_S, 300,
                            PUMP_DEFAULT_DAY_ONLY};  // interval_min / duration_s / day_only
  uint8_t fanSpeedPct = 30;                       // Grunddrehzahl im Automatikbetrieb
  uint8_t fanMaxHumidityPct = 75;                 // darüber Lüfter 100 %
  float fanMaxTempC = 28.0f;                      // darüber Lüfter 100 %
  uint8_t alertWaterLowPct = 20;                  // nur mit analogem Füllstandssensor wirksam
  float alertMaxTempC = 32.0f;
};

struct DeviceSettings {
  String name = "Smart Garden";
  String plantProfile = "kraeuter";
  String tz = "CET-1CEST,M3.5.0,M10.5.0/3";  // POSIX-TZ, Standard: Deutschland
  String wifiSsid, wifiPass;
  String mqttHost, mqttUser, mqttPass;
  uint16_t mqttPort = 1883;
};

extern Schedule schedule;
extern DeviceSettings device;

void settingsLoad();
void settingsSave();
void settingsFactoryReset();

void scheduleToJson(JsonObject out);
bool scheduleApplyJson(JsonObjectConst in, String& error);  // Teil-Update, alles oder nichts
void deviceToJson(JsonObject out);                          // ohne Passwörter
bool deviceApplyJson(JsonObjectConst in, String& error);
