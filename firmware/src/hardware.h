#pragma once
#include <Arduino.h>
#include "pins.h"

struct SensorData {
  bool waterOk = true;       // false = Schwimmer meldet "Wasser leer"
  bool climateOk = false;    // Luftsensor antwortet
  float airTempC = NAN;
  float airHumidity = NAN;
  bool waterTempOk = false;
  float waterTempC = NAN;
  bool luxOk = false;
  float lux = NAN;
};

void hwBegin();
void hwSetLight(const uint8_t pct[LIGHT_CHANNELS]);  // 0..100 % je Kanal
void hwSetPump(bool on);   // ohne Pumpe wirkungslos
void hwSetFan(uint8_t pct);  // ohne Lüfter wirkungslos
void hwStatusLed(bool on);
bool hwButtonPressed();
void hwReadSensors(SensorData& out);  // alle 2 s aufrufen (blockiert max. ~100 ms)
