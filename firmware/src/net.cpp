#include "net.h"
#include <ArduinoJson.h>
#include <PubSubClient.h>
#include <WiFi.h>
#include "controller.h"
#include "settings.h"

static WiFiClient tcp;
static PubSubClient mqtt(tcp);
static String devId, base;  // base = "smartgarden/<id>"
static bool needReconfig = false;
static bool statePending = false;
static uint32_t lastMqttTry = 0;

static void startWifi() {
  WiFi.disconnect(true);
  if (device.wifiSsid.isEmpty()) {
    WiFi.mode(WIFI_OFF);
    return;
  }
  WiFi.mode(WIFI_STA);
  WiFi.setHostname(("smartgarden-" + devId).c_str());
  WiFi.setAutoReconnect(true);
  WiFi.begin(device.wifiSsid.c_str(), device.wifiPass.c_str());
  // NTP stellt die Uhr, sobald WLAN steht; Zeitzone kommt aus den Einstellungen
  configTzTime(device.tz.c_str(), "pool.ntp.org", "time.cloudflare.com");
  log_i("WLAN verbinde mit %s", device.wifiSsid.c_str());
}

// ---------- Home Assistant MQTT-Discovery ----------

static void publishDiscovery(const char* component, const char* key, JsonDocument& cfg) {
  JsonObject dev = cfg["dev"].to<JsonObject>();
  dev["ids"][0] = "smartgarden_" + devId;
  dev["name"] = device.name;
  dev["mf"] = "Open Source Smart Garden";
  dev["mdl"] = HW_NAME;
  dev["sw"] = FW_VERSION;
  cfg["uniq_id"] = "smartgarden_" + devId + "_" + key;
  cfg["avty_t"] = base + "/avail";
  String topic = String("homeassistant/") + component + "/smartgarden_" + devId + "/" + key + "/config";
  String out;
  serializeJson(cfg, out);
  mqtt.publish(topic.c_str(), out.c_str(), true);
}

static void sensor(const char* key, const char* name, const char* tpl, const char* unit, const char* cls) {
  JsonDocument c;
  c["name"] = name;
  c["stat_t"] = base + "/status";
  c["val_tpl"] = tpl;
  if (unit) c["unit_of_meas"] = unit;
  if (cls) c["dev_cla"] = cls;
  c["stat_cla"] = "measurement";
  publishDiscovery("sensor", key, c);
}

static void publishAllDiscovery() {
  sensor("air_temp", "Lufttemperatur", "{{ value_json.s.air_temp_c }}", "°C", "temperature");
  sensor("humidity", "Luftfeuchte", "{{ value_json.s.humidity_pct }}", "%", "humidity");
  sensor("water_temp", "Wassertemperatur", "{{ value_json.s.water_temp_c }}", "°C", "temperature");

  JsonDocument w;
  w["name"] = "Wasser leer";
  w["stat_t"] = base + "/status";
  w["val_tpl"] = "{{ 'OFF' if value_json.s.water_ok else 'ON' }}";
  w["dev_cla"] = "problem";
  publishDiscovery("binary_sensor", "water_low", w);

  // Licht im JSON-Schema: {"state":"ON","brightness":0..255}
  JsonDocument l;
  l["name"] = "Pflanzenlicht";
  l["schema"] = "json";
  l["stat_t"] = base + "/light";
  l["cmd_t"] = base + "/light/set";
  l["brightness"] = true;
  publishDiscovery("light", "light", l);

  JsonDocument a;
  a["name"] = "Lichtautomatik";
  a["stat_t"] = base + "/status";
  a["val_tpl"] = "{{ 'ON' if value_json.light.mode == 'auto' else 'OFF' }}";
  a["cmd_t"] = base + "/light/auto/set";
  publishDiscovery("switch", "light_auto", a);

#if HAS_PUMP
  JsonDocument p;
  p["name"] = "Pumpe";
  p["stat_t"] = base + "/status";
  p["val_tpl"] = "{{ 'ON' if value_json.pump.on else 'OFF' }}";
  p["cmd_t"] = base + "/pump/set";
  publishDiscovery("switch", "pump", p);
#endif
}

static void publishState() {
  JsonDocument doc;
  controllerStatusJson(doc.to<JsonObject>());
  String out;
  serializeJson(doc, out);
  mqtt.publish((base + "/status").c_str(), out.c_str(), true);

  JsonDocument l;
  bool on = doc["light"]["on"];
  l["state"] = on ? "ON" : "OFF";
  l["brightness"] = (int)lroundf((doc["light"]["brightness_pct"] | 0) * 2.55f);
  out = "";
  serializeJson(l, out);
  mqtt.publish((base + "/light").c_str(), out.c_str(), true);
}

static void onMessage(char* topic, uint8_t* payload, unsigned int len) {
  String t(topic);
  String msg;
  msg.reserve(len);
  for (unsigned int i = 0; i < len; i++) msg += (char)payload[i];

  JsonDocument cmd, reply;
  if (t == base + "/light/set") {
    JsonDocument in;
    if (deserializeJson(in, msg)) return;
    cmd["cmd"] = "light";
    cmd["mode"] = "manual";
    cmd["on"] = strcmp(in["state"] | "ON", "ON") == 0;
    if (!in["brightness"].isNull()) cmd["brightness_pct"] = (int)lroundf((in["brightness"] | 0) / 2.55f);
  } else if (t == base + "/light/auto/set") {
    cmd["cmd"] = "light";
    if (msg == "ON") cmd["mode"] = "auto";
    else { cmd["mode"] = "manual"; }
  } else if (t == base + "/pump/set") {
    cmd["cmd"] = "pump";
    cmd["on"] = msg == "ON";
    cmd["duration_s"] = schedule.pump.durationSeconds;
  } else if (t == base + "/cmd") {
    // Rohbefehle im selben JSON-Format wie über BLE
    if (deserializeJson(cmd, msg)) return;
  } else {
    return;
  }
  controllerCommand(cmd.as<JsonObjectConst>(), reply.to<JsonObject>());
  String out;
  serializeJson(reply, out);
  mqtt.publish((base + "/result").c_str(), out.c_str());
}

static void mqttConnect() {
  if (device.mqttHost.isEmpty() || WiFi.status() != WL_CONNECTED) return;
  if (millis() - lastMqttTry < 10000) return;
  lastMqttTry = millis();
  mqtt.setServer(device.mqttHost.c_str(), device.mqttPort);
  mqtt.setBufferSize(1024);
  mqtt.setSocketTimeout(3);  // hält sonst bis zu 15 s die Steuerung an
  tcp.setTimeout(3);
  mqtt.setCallback(onMessage);
  String avail = base + "/avail";
  bool ok = mqtt.connect(("smartgarden-" + devId).c_str(),
                         device.mqttUser.isEmpty() ? nullptr : device.mqttUser.c_str(),
                         device.mqttUser.isEmpty() ? nullptr : device.mqttPass.c_str(),
                         avail.c_str(), 0, true, "offline");
  if (!ok) {
    log_w("MQTT-Verbindung fehlgeschlagen (%d)", mqtt.state());
    return;
  }
  mqtt.publish(avail.c_str(), "online", true);
  mqtt.subscribe((base + "/light/set").c_str());
  mqtt.subscribe((base + "/light/auto/set").c_str());
  mqtt.subscribe((base + "/pump/set").c_str());
  mqtt.subscribe((base + "/cmd").c_str());
  publishAllDiscovery();
  publishState();
  log_i("MQTT verbunden mit %s", device.mqttHost.c_str());
}

static void onStateChanged() { statePending = true; }
static void onNetSettings() { needReconfig = true; }

void netBegin() {
  uint8_t mac[6];
  WiFi.macAddress(mac);
  char id[7];
  snprintf(id, sizeof(id), "%02x%02x%02x", mac[3], mac[4], mac[5]);
  devId = id;
  base = "smartgarden/" + devId;
  controllerOnChange(onStateChanged);
  controllerOnNetworkSettings(onNetSettings);
  startWifi();
}

void netReconfigure() { needReconfig = true; }

// Läuft im Haupt-Task mit gehaltener Controller-Sperre (siehe main.cpp)
void netLoop() {
  if (needReconfig) {
    needReconfig = false;
    if (mqtt.connected()) mqtt.disconnect();
    lastMqttTry = 0;
    startWifi();
  }
  if (device.wifiSsid.isEmpty()) return;
  if (!mqtt.connected()) mqttConnect();
  if (mqtt.connected()) {
    mqtt.loop();
    if (statePending) {
      statePending = false;
      publishState();
    }
  }
}
