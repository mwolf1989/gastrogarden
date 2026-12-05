#include "hardware.h"
#include <DallasTemperature.h>
#include <OneWire.h>
#include <Wire.h>

#if LIGHT_CHANNELS == 1
static const uint8_t LIGHT_PINS[1] = {PIN_LIGHT_CH0};
#else
static const uint8_t LIGHT_PINS[2] = {PIN_LIGHT_CH0, PIN_LIGHT_CH1};
#endif
static constexpr uint32_t PWM_MAX = (1u << LIGHT_PWM_BITS) - 1;

static constexpr uint8_t ADDR_SHT4X = 0x44;  // SHT40 (SHT3x hat dieselbe Adresse, anderes Protokoll)
static constexpr uint8_t ADDR_AHT20 = 0x38;
static constexpr uint8_t ADDR_BH1750 = 0x23;

enum class Climate : uint8_t { None, SHT4x, AHT20 };
static Climate climate = Climate::None;
static bool hasBh1750 = false;

#if HAS_SENSORS
static OneWire oneWire(PIN_ONEWIRE);
static DallasTemperature ds18(&oneWire);
#endif
static bool hasDs18 = false;

static bool i2cPresent(uint8_t addr) {
  Wire.beginTransmission(addr);
  return Wire.endTransmission() == 0;
}

// Wahrgenommene Helligkeit ist nicht linear: Gamma 2,2
static uint32_t pctToDuty(uint8_t pct) {
  if (pct >= 100) return PWM_MAX;
  return (uint32_t)(powf(pct / 100.0f, 2.2f) * PWM_MAX + 0.5f);
}

static void detectClimate() {
  climate = Climate::None;
  if (i2cPresent(ADDR_SHT4X)) climate = Climate::SHT4x;
  else if (i2cPresent(ADDR_AHT20)) {
    climate = Climate::AHT20;
    Wire.beginTransmission(ADDR_AHT20);  // Initialisierung/Kalibrierung
    Wire.write(0xBE); Wire.write(0x08); Wire.write(0x00);
    Wire.endTransmission();
    delay(10);
  }
}

void hwBegin() {
  for (uint8_t i = 0; i < LIGHT_CHANNELS; i++) {
#if LIGHT_RELAY
    pinMode(LIGHT_PINS[i], OUTPUT);
    digitalWrite(LIGHT_PINS[i], LOW);
#else
    ledcAttach(LIGHT_PINS[i], LIGHT_PWM_FREQ, LIGHT_PWM_BITS);
    ledcWrite(LIGHT_PINS[i], 0);
#endif
  }
#if HAS_PUMP
  pinMode(PIN_PUMP, OUTPUT);
  digitalWrite(PIN_PUMP, LOW);
#endif
#if HAS_FAN
  ledcAttach(PIN_FAN, 25000, 8);
  ledcWrite(PIN_FAN, 0);
#endif
  pinMode(PIN_FLOAT_EMPTY, INPUT_PULLUP);
  pinMode(PIN_BUTTON, INPUT_PULLUP);
  pinMode(PIN_STATUS_LED, OUTPUT);
  hwStatusLed(false);

#if HAS_SENSORS
  Wire.begin(PIN_I2C_SDA, PIN_I2C_SCL, 100000);
  detectClimate();
  hasBh1750 = i2cPresent(ADDR_BH1750);
  if (hasBh1750) {
    Wire.beginTransmission(ADDR_BH1750);
    Wire.write(0x10);  // kontinuierlich, hohe Auflösung
    Wire.endTransmission();
  }

  ds18.begin();
  hasDs18 = ds18.getDeviceCount() > 0;
  ds18.setResolution(11);  // 0,125 °C, ~375 ms
  ds18.setWaitForConversion(false);
  if (hasDs18) ds18.requestTemperatures();
#endif

  log_i("Hardware %s: Klima=%d BH1750=%d DS18B20=%d", HW_NAME, (int)climate, hasBh1750, hasDs18);
}

void hwSetLight(const uint8_t pct[LIGHT_CHANNELS]) {
#if LIGHT_RELAY
  for (uint8_t i = 0; i < LIGHT_CHANNELS; i++) digitalWrite(LIGHT_PINS[i], pct[i] > 0 ? HIGH : LOW);
#else
  for (uint8_t i = 0; i < LIGHT_CHANNELS; i++) ledcWrite(LIGHT_PINS[i], pctToDuty(pct[i]));
#endif
}

void hwSetPump(bool on) {
#if HAS_PUMP
  digitalWrite(PIN_PUMP, on ? HIGH : LOW);
#else
  (void)on;
#endif
}

void hwSetFan(uint8_t pct) {
#if HAS_FAN
  ledcWrite(PIN_FAN, (uint32_t)pct * 255 / 100);
#else
  (void)pct;
#endif
}

void hwStatusLed(bool on) { digitalWrite(PIN_STATUS_LED, on ? STATUS_LED_ACTIVE : !STATUS_LED_ACTIVE); }

bool hwButtonPressed() { return digitalRead(PIN_BUTTON) == LOW; }

static uint8_t crc8(const uint8_t* d, size_t n) {  // Sensirion-CRC
  uint8_t crc = 0xFF;
  for (size_t i = 0; i < n; i++) {
    crc ^= d[i];
    for (int b = 0; b < 8; b++) crc = (crc & 0x80) ? (crc << 1) ^ 0x31 : crc << 1;
  }
  return crc;
}

static bool readSht4x(float& t, float& h) {
  Wire.beginTransmission(ADDR_SHT4X);
  Wire.write(0xFD);  // Messung, hohe Genauigkeit
  if (Wire.endTransmission() != 0) return false;
  delay(10);
  if (Wire.requestFrom(ADDR_SHT4X, (uint8_t)6) != 6) return false;
  uint8_t d[6];
  for (auto& b : d) b = Wire.read();
  if (crc8(d, 2) != d[2] || crc8(d + 3, 2) != d[5]) return false;
  t = -45.0f + 175.0f * ((d[0] << 8) | d[1]) / 65535.0f;
  h = constrain(-6.0f + 125.0f * ((d[3] << 8) | d[4]) / 65535.0f, 0.0f, 100.0f);
  return true;
}

static bool readAht20(float& t, float& h) {
  Wire.beginTransmission(ADDR_AHT20);
  Wire.write(0xAC); Wire.write(0x33); Wire.write(0x00);
  if (Wire.endTransmission() != 0) return false;
  delay(80);
  if (Wire.requestFrom(ADDR_AHT20, (uint8_t)6) != 6) return false;
  uint8_t d[6];
  for (auto& b : d) b = Wire.read();
  if (d[0] & 0x80) return false;  // noch beschäftigt
  uint32_t rh = ((uint32_t)d[1] << 12) | ((uint32_t)d[2] << 4) | (d[3] >> 4);
  uint32_t rt = (((uint32_t)d[3] & 0x0F) << 16) | ((uint32_t)d[4] << 8) | d[5];
  h = rh * 100.0f / 1048576.0f;
  t = rt * 200.0f / 1048576.0f - 50.0f;
  return true;
}

void hwReadSensors(SensorData& s) {
  // Schwimmer entprellen: 3 gleiche Messungen in Folge (Wellen beim Nachfüllen)
  static uint8_t streak = 0;
  static bool last = true;
  bool ok = digitalRead(PIN_FLOAT_EMPTY) != FLOAT_EMPTY_LEVEL;
  if (ok == last) { if (streak < 3) streak++; } else { streak = 0; last = ok; }
  if (streak >= 3) s.waterOk = ok;
#if !HAS_SENSORS
  return;  // Lite: nur der (optionale) Schwimmer
#endif

  // Luft; nach Ausfall alle 30 s neu suchen (Sensor nachträglich eingesteckt)
  static uint32_t lastDetect = 0;
  if (climate == Climate::None && millis() - lastDetect > 30000) { lastDetect = millis(); detectClimate(); }
  float t = NAN, h = NAN;
  bool cok = false;
  if (climate == Climate::SHT4x) cok = readSht4x(t, h);
  else if (climate == Climate::AHT20) cok = readAht20(t, h);
  s.climateOk = cok;
  if (cok) { s.airTempC = t; s.airHumidity = h; }

  // Wasser: Messung wurde beim letzten Aufruf gestartet (nicht blockierend)
#if HAS_SENSORS
  if (hasDs18) {
    float wt = ds18.getTempCByIndex(0);
    s.waterTempOk = wt > -50 && wt < 85;  // 85 °C = Power-on-Wert, -127 = Fehler
    if (s.waterTempOk) s.waterTempC = wt;
    ds18.requestTemperatures();
  }
#endif

  s.luxOk = false;
  if (hasBh1750 && Wire.requestFrom(ADDR_BH1750, (uint8_t)2) == 2) {
    uint16_t raw = (Wire.read() << 8) | Wire.read();
    s.lux = raw / 1.2f;
    s.luxOk = true;
  }
}
