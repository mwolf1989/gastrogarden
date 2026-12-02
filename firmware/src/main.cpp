// Open Source Smart Garden – Firmware
// Licht nach Zeitplan, Sensoren, BLE für die App, optional WLAN/MQTT für Home Assistant.
#include <Arduino.h>
#include "ble_api.h"
#include "controller.h"
#include "hardware.h"
#include "net.h"
#include "settings.h"

extern volatile uint32_t rebootAt;

// Taster: kurz = Licht an/aus, 3 s = Kopplungsmodus (2 min), 10 s = Werkseinstellungen
static void handleButton() {
  static uint32_t downSince = 0;
  static bool wasDown = false;
  bool down = hwButtonPressed();
  uint32_t now = millis();
  if (down && !wasDown) downSince = now;
  if (!down && wasDown) {
    uint32_t held = now - downSince;
    if (held >= 10000) {
      log_w("Werkseinstellungen");
      settingsFactoryReset();
      bleClearBonds();
      rebootAt = now + 500;
    } else if (held >= 3000) {
      bleStartPairing(120);
    } else if (held >= 50) {
      controllerToggleLight();
    }
  }
  wasDown = down;
}

// Status-LED: blinkt schnell im Kopplungsmodus, blinkt langsam bei "Wasser leer", sonst aus
static void handleStatusLed() {
  uint32_t ms = millis();
  bool on = false;
  if (blePairingActive()) on = (ms / 150) % 2;
  else on = !controllerWaterOk() && (ms / 1000) % 2;
  hwStatusLed(on);
}

void setup() {
  Serial.begin(115200);
  log_i("Smart Garden %s (%s)", FW_VERSION, HW_NAME);
  settingsLoad();
  hwBegin();
  controllerBegin();
  bleBegin();
  netBegin();
}

void loop() {
  controllerLock();
  controllerLoop();
  netLoop();
  handleButton();
  handleStatusLed();
  controllerUnlock();

  if (rebootAt && (int32_t)(millis() - rebootAt) >= 0) ESP.restart();
  delay(10);
}
