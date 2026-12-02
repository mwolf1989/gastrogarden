#include "settings.h"
#include <Preferences.h>

Schedule schedule;
DeviceSettings device;
static Preferences prefs;
static const char* NS = "garden";

template <typename T>
static bool num(JsonVariantConst v, float lo, float hi, T& out, const char* field, String& err) {
  if (v.isNull()) return true;
  if (!v.is<float>()) { err = String(field) + ": Zahl erwartet"; return false; }
  float x = v.as<float>();
  if (x < lo || x > hi) { err = String(field) + ": erlaubt " + String(lo, 0) + ".." + String(hi, 0); return false; }
  out = (T)x;
  return true;
}

static bool str(JsonVariantConst v, String& out, size_t maxLen, const char* field, String& err) {
  if (v.isNull()) return true;
  if (!v.is<const char*>()) { err = String(field) + ": Text erwartet"; return false; }
  const char* s = v.as<const char*>();
  if (strlen(s) > maxLen) { err = String(field) + ": zu lang"; return false; }
  out = s;
  return true;
}

void scheduleToJson(JsonObject o) {
  char buf[6];
  JsonObject l = o["light"].to<JsonObject>();
  garden::formatHHMM(schedule.light.onMinute, buf);  l["on"] = buf;
  garden::formatHHMM(schedule.light.offMinute, buf); l["off"] = buf;
  l["brightness_pct"] = schedule.brightnessPct;
  l["sunrise_min"] = schedule.light.rampMinutes;
  JsonArray ch = l["channels_pct"].to<JsonArray>();
  for (uint8_t i = 0; i < LIGHT_CHANNELS; i++) ch.add(schedule.channelsPct[i]);
  JsonObject p = o["pump"].to<JsonObject>();
  p["interval_min"] = schedule.pump.enabled ? schedule.pump.intervalMinutes : 0;
  p["duration_s"] = schedule.pump.durationSeconds;
  p["day_only"] = schedule.pump.dayOnly;
  JsonObject f = o["fan"].to<JsonObject>();
  f["speed_pct"] = schedule.fanSpeedPct;
  f["max_humidity_pct"] = schedule.fanMaxHumidityPct;
  f["max_temp_c"] = schedule.fanMaxTempC;
  JsonObject a = o["alerts"].to<JsonObject>();
  a["water_low_pct"] = schedule.alertWaterLowPct;
  a["max_temp_c"] = schedule.alertMaxTempC;
}

bool scheduleApplyJson(JsonObjectConst in, String& err) {
  Schedule s = schedule;  // auf Kopie arbeiten, nur bei Erfolg übernehmen
  JsonObjectConst l = in["light"];
  if (!l.isNull()) {
    for (const char* key : {"on", "off"}) {
      if (l[key].isNull()) continue;
      int m = garden::parseHHMM(l[key] | "");
      if (m < 0) { err = String("light.") + key + ": Format HH:MM"; return false; }
      (strcmp(key, "on") == 0 ? s.light.onMinute : s.light.offMinute) = m;
    }
    if (!num(l["brightness_pct"], 0, 100, s.brightnessPct, "light.brightness_pct", err)) return false;
    if (!num(l["sunrise_min"], 0, 240, s.light.rampMinutes, "light.sunrise_min", err)) return false;
    JsonArrayConst ch = l["channels_pct"];
    if (!ch.isNull()) {
      if (ch.size() != LIGHT_CHANNELS) { err = String("light.channels_pct: ") + LIGHT_CHANNELS + " Werte erwartet"; return false; }
      for (uint8_t i = 0; i < LIGHT_CHANNELS; i++)
        if (!num(ch[i], 0, 100, s.channelsPct[i], "light.channels_pct", err)) return false;
    }
    s.light.enabled = s.brightnessPct > 0;
  }
  JsonObjectConst p = in["pump"];
  if (!p.isNull()) {
    uint32_t interval = s.pump.enabled ? s.pump.intervalMinutes : 0;
    if (!num(p["interval_min"], 0, 24 * 60, interval, "pump.interval_min", err)) return false;
    if (!num(p["duration_s"], 1, 600, s.pump.durationSeconds, "pump.duration_s", err)) return false;
    if (!p["day_only"].isNull()) {
      if (!p["day_only"].is<bool>()) { err = "pump.day_only: true/false erwartet"; return false; }
      s.pump.dayOnly = p["day_only"].as<bool>();
    }
    s.pump.enabled = interval > 0;  // 0 = Pumpenplan aus
    if (interval > 0) s.pump.intervalMinutes = interval;
  }
  JsonObjectConst f = in["fan"];
  if (!f.isNull()) {
    if (!num(f["speed_pct"], 0, 100, s.fanSpeedPct, "fan.speed_pct", err)) return false;
    if (!num(f["max_humidity_pct"], 0, 100, s.fanMaxHumidityPct, "fan.max_humidity_pct", err)) return false;
    if (!num(f["max_temp_c"], 0, 60, s.fanMaxTempC, "fan.max_temp_c", err)) return false;
  }
  JsonObjectConst a = in["alerts"];
  if (!a.isNull()) {
    if (!num(a["water_low_pct"], 0, 100, s.alertWaterLowPct, "alerts.water_low_pct", err)) return false;
    if (!num(a["max_temp_c"], 0, 60, s.alertMaxTempC, "alerts.max_temp_c", err)) return false;
  }
  schedule = s;
  return true;
}

void deviceToJson(JsonObject o) {
  o["name"] = device.name;
  o["plant_profile"] = device.plantProfile;
  o["tz"] = device.tz;
  o["wifi_ssid"] = device.wifiSsid;
  o["mqtt_host"] = device.mqttHost;
  o["mqtt_port"] = device.mqttPort;
  o["mqtt_user"] = device.mqttUser;
}

bool deviceApplyJson(JsonObjectConst in, String& err) {
  DeviceSettings d = device;
  if (!str(in["name"], d.name, 32, "name", err)) return false;
  if (!str(in["plant_profile"], d.plantProfile, 32, "plant_profile", err)) return false;
  if (!str(in["tz"], d.tz, 64, "tz", err)) return false;
  if (!str(in["wifi_ssid"], d.wifiSsid, 32, "wifi_ssid", err)) return false;
  if (!str(in["wifi_pass"], d.wifiPass, 64, "wifi_pass", err)) return false;
  if (!str(in["mqtt_host"], d.mqttHost, 64, "mqtt_host", err)) return false;
  if (!num(in["mqtt_port"], 1, 65535, d.mqttPort, "mqtt_port", err)) return false;
  if (!str(in["mqtt_user"], d.mqttUser, 32, "mqtt_user", err)) return false;
  if (!str(in["mqtt_pass"], d.mqttPass, 64, "mqtt_pass", err)) return false;
  device = d;
  return true;
}

void settingsLoad() {
  prefs.begin(NS, true);
  String sched = prefs.getString("sched", "");
  String dev = prefs.getString("device", "");
  prefs.end();
  JsonDocument doc;
  String err;
  if (!sched.isEmpty() && !deserializeJson(doc, sched) && !scheduleApplyJson(doc.as<JsonObjectConst>(), err))
    log_w("Gespeicherter Zeitplan ungültig: %s", err.c_str());
  // Geräte-Einstellungen inkl. Passwörter (nur intern gespeichert, nie über BLE lesbar)
  if (!dev.isEmpty() && !deserializeJson(doc, dev) && !deviceApplyJson(doc.as<JsonObjectConst>(), err))
    log_w("Gespeicherte Einstellungen ungültig: %s", err.c_str());
}

void settingsSave() {
  JsonDocument doc;
  String out;
  scheduleToJson(doc.to<JsonObject>());
  serializeJson(doc, out);
  prefs.begin(NS, false);
  prefs.putString("sched", out);
  doc.clear();
  out = "";
  JsonObject d = doc.to<JsonObject>();
  deviceToJson(d);
  d["wifi_pass"] = device.wifiPass;
  d["mqtt_pass"] = device.mqttPass;
  serializeJson(doc, out);
  prefs.putString("device", out);
  prefs.end();
}

void settingsFactoryReset() {
  prefs.begin(NS, false);
  prefs.clear();
  prefs.end();
  schedule = Schedule();
  device = DeviceSettings();
}
