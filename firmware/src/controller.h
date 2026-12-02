#pragma once
// Zentrale Steuerlogik. BLE und MQTT rufen nur diese Funktionen auf,
// damit sich beide Schnittstellen gleich verhalten. JSON-Formate: docs/BLE.md
#include <Arduino.h>
#include <ArduinoJson.h>
#include "hardware.h"

void controllerBegin();
void controllerLoop();  // so oft wie möglich aufrufen

void controllerStatusJson(JsonObject out);   // Status-Characteristic
void controllerHistoryJson(JsonObject out);  // History-Characteristic (Seite aus letztem "history"-Befehl)

// Führt einen Befehl aus. Ergebnis landet in "last" im Status und in reply.
// Rückgabe: true bei Erfolg.
bool controllerCommand(JsonObjectConst cmd, JsonObject reply);

// Schedule/Settings schreiben (Teil-Update, wird gespeichert)
bool controllerWriteSchedule(JsonObjectConst in, String& err);
bool controllerWriteSettings(JsonObjectConst in, String& err);

// Ergebnis eines Schreibzugriffs (z. B. Schedule) als "last" im Status vermerken
void controllerSetLast(const char* what, bool ok, const String& err = String());

// Schutz für Zugriffe aus anderen Tasks (BLE-Callbacks laufen im NimBLE-Task)
void controllerLock();
void controllerUnlock();

// Taster: kurz = Licht an/aus (manuell), 3 s = Kopplungsmodus, 10 s = Werkseinstellungen
void controllerToggleLight();

uint32_t controllerUpdateCounter();
bool controllerWaterOk();  // steigt bei jeder sichtbaren Änderung

// Wird aufgerufen, wenn sich der Status sichtbar geändert hat (BLE-Notify, MQTT-Publish)
using StateListener = void (*)();
void controllerOnChange(StateListener l);

// Wird nach Änderungen an WLAN/MQTT-Einstellungen aufgerufen
void controllerOnNetworkSettings(StateListener l);
