#include "controller.h"
#include <sys/time.h>
#include <time.h>
#include "garden_logic.h"
#include "settings.h"

static SemaphoreHandle_t mutex = nullptr;  // in controllerBegin() angelegt

volatile uint32_t rebootAt = 0;  // von main.cpp ausgewertet

enum class Mode : uint8_t { Auto, Manual };
static const char* modeStr(Mode m) { return m == Mode::Auto ? "auto" : "manual"; }

static SensorData sensors;
static garden::PumpController pump{garden::PumpSchedule()};  // Plan kommt in controllerBegin()
static bool timeValid = false;

// Licht
static Mode lightMode = Mode::Auto;
static bool lightOnManual = true;
static uint8_t lightBrightnessManual = 80;
static uint32_t lightManualUntil = 0;  // 0 = bis zum nächsten Schaltpunkt
static uint8_t lightOut[LIGHT_CHANNELS] = {};
static float lightFactorNow = 0;
static uint32_t lastScheduleMinute = UINT32_MAX;

// Pumpe
static bool pumpOn = false;
static bool pumpManual = false;

// Lüfter
static Mode fanMode = Mode::Auto;
static uint8_t fanManualPct = 0;
static uint8_t fanOut = 0;

// Änderungen und letzter Befehl
static uint32_t updateCounter = 0;
static bool changed = false;
static String lastCmd;
static bool lastOk = true;
static String lastErr;

static constexpr uint8_t MAX_LISTENERS = 4;
static StateListener listeners[MAX_LISTENERS];
static uint8_t listenerCount = 0;
static StateListener netListener = nullptr;

// ---------- Verlauf: 48 h, ein Punkt alle 10 min ----------
static constexpr uint16_t HIST_POINTS = 288;
static constexpr uint32_t HIST_INTERVAL_S = 600;
static constexpr uint8_t HIST_PAGE_ROWS = 12;
static constexpr int16_t HIST_NONE = INT16_MIN;
struct HistPoint {
  uint32_t t;
  int16_t tempX10;
  int16_t humX10;
  int16_t waterTempX10;
  int8_t waterOk;   // 1/0
  uint8_t lightPct;
};
static HistPoint hist[HIST_POINTS];
static uint16_t histHead = 0, histCount = 0;
static uint16_t histHours = 24, histPage = 0;

static uint32_t uptimeS() { return millis() / 1000; }

void controllerOnChange(StateListener l) {
  if (listenerCount < MAX_LISTENERS) listeners[listenerCount++] = l;
}
void controllerOnNetworkSettings(StateListener l) { netListener = l; }
uint32_t controllerUpdateCounter() { return updateCounter; }
bool controllerWaterOk() { return sensors.waterOk; }

static void applyTimezone() {
  setenv("TZ", device.tz.c_str(), 1);
  tzset();
}

static bool localSecondOfDay(uint32_t& sod) {
  time_t now = time(nullptr);
  if (now < 1700000000) return false;  // Uhr noch nicht gestellt
  struct tm lt;
  localtime_r(&now, &lt);
  sod = lt.tm_hour * 3600 + lt.tm_min * 60 + lt.tm_sec;
  return true;
}

void controllerBegin() {
  if (!mutex) mutex = xSemaphoreCreateMutex();
  applyTimezone();
  pump.setSchedule(schedule.pump);
}

// ---------- Regelung ----------

static void setLightOutputs(float factor, uint8_t brightnessPct) {
  uint8_t target[LIGHT_CHANNELS];
  for (uint8_t i = 0; i < LIGHT_CHANNELS; i++)
    target[i] = (uint8_t)(factor * brightnessPct * schedule.channelsPct[i] / 100.0f + 0.5f);
  lightFactorNow = factor * brightnessPct / 100.0f;
  if (memcmp(target, lightOut, sizeof(target)) != 0) {
    memcpy(lightOut, target, sizeof(target));
    hwSetLight(lightOut);
    changed = true;
  }
}

static void updateLight() {
  uint32_t sod = 0;
  timeValid = localSecondOfDay(sod);

  if (lightMode == Mode::Manual) {
    // Manuell endet nach Ablauf oder (ohne Dauer) am nächsten Schaltpunkt des Plans
    bool expired = lightManualUntil && (int32_t)(uptimeS() - lightManualUntil) >= 0;
    if (!lightManualUntil && timeValid) {
      uint32_t minute = sod / 60;
      if (lastScheduleMinute != UINT32_MAX && minute != lastScheduleMinute &&
          (minute == schedule.light.onMinute || minute == schedule.light.offMinute))
        expired = true;
    }
    if (expired) { lightMode = Mode::Auto; changed = true; }
  }
  if (timeValid) lastScheduleMinute = sod / 60;

  if (lightMode == Mode::Manual) {
    setLightOutputs(lightOnManual ? 1.0f : 0.0f, lightBrightnessManual);
  } else {
    // Ohne gültige Uhrzeit bleibt das Licht aus; die App stellt die Uhr beim Verbinden.
    float f = timeValid ? garden::lightFactor(schedule.light, sod) : 0.0f;
    setLightOutputs(f, schedule.brightnessPct);
  }
}

static void updatePump() {
#if !HAS_PUMP
  return;
#endif
  // Ohne gültige Uhrzeit gilt immer "Tag": lieber pumpen als die Pflanzen austrocknen lassen
  uint32_t sod = 0;
  bool isDay = !localSecondOfDay(sod) || garden::isDaytime(schedule.light, sod);
  bool on = pump.update(uptimeS(), sensors.waterOk, isDay);
  if (on != pumpOn) {
    pumpOn = on;
    if (!on) pumpManual = false;  // nach manuellem Lauf zurück zu "auto"
    hwSetPump(on);
    changed = true;
  }
}

static void updateFan() {
#if !HAS_FAN
  return;
#endif
  uint8_t pct;
  if (fanMode == Mode::Manual) {
    pct = fanManualPct;
  } else {
    pct = schedule.fanSpeedPct;
    if (sensors.climateOk &&
        (sensors.airTempC > schedule.fanMaxTempC || sensors.airHumidity > schedule.fanMaxHumidityPct))
      pct = 100;
  }
  if (pct != fanOut) {
    fanOut = pct;
    hwSetFan(pct);
    changed = true;
  }
}

static void recordHistory() {
  static uint32_t lastSlot = 0;
  if (!timeValid) return;
  uint32_t now = time(nullptr);
  uint32_t slot = now / HIST_INTERVAL_S;
  if (slot == lastSlot) return;
  lastSlot = slot;
  HistPoint& p = hist[histHead];
  p.t = slot * HIST_INTERVAL_S;
  p.tempX10 = sensors.climateOk ? (int16_t)lroundf(sensors.airTempC * 10) : HIST_NONE;
  p.humX10 = sensors.climateOk ? (int16_t)lroundf(sensors.airHumidity * 10) : HIST_NONE;
  p.waterTempX10 = sensors.waterTempOk ? (int16_t)lroundf(sensors.waterTempC * 10) : HIST_NONE;
  p.waterOk = sensors.waterOk ? 1 : 0;
  p.lightPct = (uint8_t)lroundf(lightFactorNow * 100);
  histHead = (histHead + 1) % HIST_POINTS;
  if (histCount < HIST_POINTS) histCount++;
}

void controllerLoop() {
  static uint32_t lastSensor = 0, lastTick = 0, lastPeriodic = 0, lastNotify = 0;
  const uint32_t ms = millis();

  if (ms - lastSensor >= 2000) {
    lastSensor = ms;
    bool wasOk = sensors.waterOk;
    hwReadSensors(sensors);
    if (wasOk != sensors.waterOk) changed = true;
  }
  if (ms - lastTick >= 250) {
    lastTick = ms;
    updateLight();
    updatePump();
    updateFan();
    recordHistory();
  }
  // Sensorwerte schwanken ständig: spätestens alle 10 s melden
  if (ms - lastPeriodic >= 10000) { lastPeriodic = ms; changed = true; }
  // Höchstens alle 2 s benachrichtigen (Protokoll), Befehle lösen sofort aus (lastNotify = 0)
  if (changed && ms - lastNotify >= 2000) {
    changed = false;
    lastNotify = ms;
    updateCounter++;
    for (uint8_t i = 0; i < listenerCount; i++) listeners[i]();
  }
}

static void notifyNow() {
  changed = false;
  updateCounter++;
  for (uint8_t i = 0; i < listenerCount; i++) listeners[i]();
}

// ---------- JSON ----------

static void putFloat(JsonObject o, const char* key, float v, bool valid, bool integer = false) {
  if (!valid || isnan(v)) { o[key] = nullptr; return; }
  if (integer) o[key] = (int)lroundf(v);
  else o[key] = roundf(v * 10) / 10;
}

void controllerStatusJson(JsonObject o) {
  o["u"] = updateCounter;
  o["fw"] = FW_VERSION;
  o["up"] = uptimeS();
  o["t"] = timeValid ? (uint32_t)time(nullptr) : 0;

  JsonObject s = o["s"].to<JsonObject>();
  putFloat(s, "air_temp_c", sensors.airTempC, sensors.climateOk);
  putFloat(s, "humidity_pct", sensors.airHumidity, sensors.climateOk, true);
  s["water_ok"] = sensors.waterOk;   // Schwimmer: false = Wasser leer
  s["water_level_pct"] = nullptr;    // stufenlos erst mit Drucksensor (große Version)
  putFloat(s, "water_temp_c", sensors.waterTempC, sensors.waterTempOk);
  putFloat(s, "light_lux", sensors.lux, sensors.luxOk, true);

  JsonObject l = o["light"].to<JsonObject>();
  l["on"] = lightFactorNow > 0;
  l["brightness_pct"] = (int)lroundf(lightFactorNow * 100);
  JsonArray ch = l["channels_pct"].to<JsonArray>();
  for (uint8_t i = 0; i < LIGHT_CHANNELS; i++) ch.add(lightOut[i]);
  l["mode"] = modeStr(lightMode);

#if HAS_PUMP  // laut Protokoll fehlt "pump", wenn es keine gibt
  JsonObject p = o["pump"].to<JsonObject>();
  p["on"] = pumpOn;
  p["mode"] = pumpManual ? "manual" : "auto";
  p["next_s"] = pump.secondsUntilNext(uptimeS());
  p["blocked"] = pump.block() == garden::PumpBlock::WaterLow ? "water_low"
               : pump.block() == garden::PumpBlock::Night    ? "night"
               : pump.block() == garden::PumpBlock::Disabled ? "off" : nullptr;
#endif
#if HAS_FAN
  JsonObject f = o["fan"].to<JsonObject>();
  f["on"] = fanOut > 0;
  f["speed_pct"] = fanOut;
  f["mode"] = modeStr(fanMode);
#endif

  JsonArray a = o["alerts"].to<JsonArray>();
  if (!sensors.waterOk) a.add("water_low");
  if (sensors.climateOk && sensors.airTempC > schedule.alertMaxTempC) a.add("temp_high");
#if HAS_SENSORS  // Lite hat keine Sensoren, also auch keinen Sensorfehler
  if (!sensors.climateOk) a.add("sensor_error");
#endif
  if (!timeValid) a.add("time_not_set");

  if (lastCmd.length()) {
    JsonObject last = o["last"].to<JsonObject>();
    last["cmd"] = lastCmd;
    last["ok"] = lastOk;
    if (!lastOk) last["err"] = lastErr;
  }
}

void controllerHistoryJson(JsonObject o) {
  // Nur Punkte der letzten `histHours` Stunden, älteste zuerst
  uint32_t now = time(nullptr);
  uint32_t from = now > histHours * 3600u ? now - histHours * 3600u : 0;
  uint16_t startIdx = (histHead + HIST_POINTS - histCount) % HIST_POINTS;
  uint16_t skip = 0;
  while (skip < histCount && hist[(startIdx + skip) % HIST_POINTS].t < from) skip++;
  uint16_t n = histCount - skip;
  uint16_t pages = n ? (n + HIST_PAGE_ROWS - 1) / HIST_PAGE_ROWS : 0;

  o["page"] = histPage;
  o["pages"] = pages;
  o["interval_s"] = HIST_INTERVAL_S;
  JsonArray cols = o["cols"].to<JsonArray>();
  for (const char* c : {"t", "air_temp_c", "humidity_pct", "water_temp_c", "water_ok", "light_pct"}) cols.add(c);
  JsonArray rows = o["rows"].to<JsonArray>();
  for (uint16_t i = 0; i < HIST_PAGE_ROWS; i++) {
    uint32_t k = (uint32_t)histPage * HIST_PAGE_ROWS + i;
    if (k >= n) break;
    const HistPoint& p = hist[(startIdx + skip + k) % HIST_POINTS];
    JsonArray r = rows.add<JsonArray>();
    r.add(p.t);
    if (p.tempX10 == HIST_NONE) r.add(nullptr); else r.add(p.tempX10 / 10.0f);
    if (p.humX10 == HIST_NONE) r.add(nullptr); else r.add((int)lroundf(p.humX10 / 10.0f));
    if (p.waterTempX10 == HIST_NONE) r.add(nullptr); else r.add(p.waterTempX10 / 10.0f);
    r.add(p.waterOk);
    r.add(p.lightPct);
  }
}

// ---------- Befehle ----------

void controllerLock() { xSemaphoreTake(mutex, portMAX_DELAY); }
void controllerUnlock() { xSemaphoreGive(mutex); }

void controllerSetLast(const char* what, bool ok, const String& err) {
  lastCmd = what;
  lastOk = ok;
  lastErr = err;
  notifyNow();
}

void controllerToggleLight() {
  bool isOn = lightFactorNow > 0;
  lightMode = Mode::Manual;
  lightOnManual = !isOn;
  if (lightBrightnessManual == 0) lightBrightnessManual = schedule.brightnessPct;
  lightManualUntil = 0;
  updateLight();
  notifyNow();
}

static bool result(JsonObject r, const char* cmd, bool ok, const String& err = String()) {
  lastCmd = cmd;
  lastOk = ok;
  lastErr = err;
  r["cmd"] = cmd;
  r["ok"] = ok;
  if (!ok) r["err"] = err;
  notifyNow();
  return ok;
}

static bool parseMode(JsonVariantConst v, Mode& m) {
  if (v.isNull()) return true;
  const char* s = v | "";
  if (!strcmp(s, "auto")) { m = Mode::Auto; return true; }
  if (!strcmp(s, "manual")) { m = Mode::Manual; return true; }
  return false;
}

bool controllerCommand(JsonObjectConst c, JsonObject r) {
  const char* cmd = c["cmd"] | "";

  if (!strcmp(cmd, "light")) {
    // {"cmd":"light","on":true,"brightness_pct":60,"mode":"manual","minutes":60}  /  {"cmd":"light","mode":"auto"}
    Mode m = c["on"].isNull() && c["brightness_pct"].isNull() ? lightMode : Mode::Manual;
    if (!parseMode(c["mode"], m)) return result(r, cmd, false, "mode: auto|manual");
    int b = c["brightness_pct"] | (int)lightBrightnessManual;
    if (b < 0 || b > 100) return result(r, cmd, false, "brightness_pct: 0..100");
    if (m == Mode::Manual) {
      if (lightMode != Mode::Manual) lightOnManual = true;
      lightOnManual = c["on"] | lightOnManual;
      lightBrightnessManual = b;
      uint32_t minutes = c["minutes"] | 0;
      lightManualUntil = minutes ? uptimeS() + minutes * 60 : 0;
    }
    lightMode = m;
    updateLight();
#if HAS_PUMP
  } else if (!strcmp(cmd, "pump")) {
    // {"cmd":"pump","on":true,"duration_s":30}  /  {"cmd":"pump","on":false}
    if (c["on"] | true) {
      if (!pump.startManual(uptimeS(), c["duration_s"] | 10, sensors.waterOk))
        return result(r, cmd, false, "Wasserstand zu niedrig");
      pumpManual = true;
    } else {
      pump.stop(uptimeS());
    }
    updatePump();
#endif
#if HAS_FAN
  } else if (!strcmp(cmd, "fan")) {
    // {"cmd":"fan","on":false,"mode":"manual"}  /  {"cmd":"fan","speed_pct":70}  /  {"cmd":"fan","mode":"auto"}
    Mode m = c["on"].isNull() && c["speed_pct"].isNull() ? fanMode : Mode::Manual;
    if (!parseMode(c["mode"], m)) return result(r, cmd, false, "mode: auto|manual");
    if (m == Mode::Manual) {
      int pct = c["speed_pct"] | (c["on"] | true ? 100 : 0);
      if (!c["on"].isNull() && !c["on"].as<bool>()) pct = 0;
      if (pct < 0 || pct > 100) return result(r, cmd, false, "speed_pct: 0..100");
      fanManualPct = pct;
    }
    fanMode = m;
    updateFan();
#endif
  } else if (!strcmp(cmd, "time")) {
    // {"cmd":"time","epoch":1764702240,"tz":"CET-1CEST,M3.5.0,M10.5.0/3"}
    uint32_t epoch = c["epoch"] | 0;
    if (epoch < 1700000000) return result(r, cmd, false, "epoch ungültig");
    struct timeval tv = {(time_t)epoch, 0};
    settimeofday(&tv, nullptr);
    const char* tz = c["tz"] | (const char*)nullptr;
    if (tz && device.tz != tz && strlen(tz) <= 64) {
      device.tz = tz;
      settingsSave();
    }
    applyTimezone();
    updateLight();
  } else if (!strcmp(cmd, "history")) {
    // {"cmd":"history","hours":24,"page":0}
    int hours = c["hours"] | 24;
    int page = c["page"] | 0;
    if (hours < 1 || hours > 48 || page < 0) return result(r, cmd, false, "hours: 1..48, page >= 0");
    histHours = hours;
    histPage = page;
  } else if (!strcmp(cmd, "reboot")) {
    rebootAt = millis() + 1000;  // erst antworten, dann neu starten (main.cpp)
  } else if (!strcmp(cmd, "factory_reset")) {
    settingsFactoryReset();
    rebootAt = millis() + 1000;
  } else {
    return result(r, cmd[0] ? cmd : "?", false, "unbekannter Befehl");
  }
  return result(r, cmd, true);
}

bool controllerWriteSchedule(JsonObjectConst in, String& err) {
  if (!scheduleApplyJson(in, err)) return false;
  settingsSave();
  pump.setSchedule(schedule.pump);
  updateLight();
  updateFan();
  notifyNow();
  return true;
}

bool controllerWriteSettings(JsonObjectConst in, String& err) {
  if (!deviceApplyJson(in, err)) return false;
  settingsSave();
  applyTimezone();
  if (netListener) netListener();
  notifyNow();
  return true;
}
