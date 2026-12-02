#include "ble_api.h"
#include <ArduinoJson.h>
#include <NimBLEDevice.h>
#include <esp_mac.h>
#include "controller.h"
#include "settings.h"

#define UUID(n) "6e7a000" #n "-5347-4152-4445-4e0000000001"
static const char* SVC_UUID = UUID(1);

static NimBLEServer* server = nullptr;
static NimBLECharacteristic* chStatus = nullptr;
static NimBLECharacteristic* chCommand = nullptr;
static uint32_t pairingUntil = 0;
static uint32_t lastNotifiedCounter = 0;
static String deviceName;
static int knownBonds = 0;  // Anzahl akzeptierter Kopplungen

static constexpr size_t MAX_JSON = 512;  // Long-Read/Write-Grenze laut Protokoll

bool blePairingActive() { return (int32_t)(pairingUntil - millis()) > 0; }
void bleStartPairing(uint32_t seconds) {
  pairingUntil = millis() + seconds * 1000;
  log_i("Kopplungsmodus für %u s", seconds);
}
void bleClearBonds() {
  NimBLEDevice::deleteAllBonds();
  knownBonds = 0;
}

static void setJson(NimBLECharacteristic* c, JsonDocument& doc) {
  char buf[MAX_JSON];
  size_t n = serializeJson(doc, buf, sizeof(buf));
  if (n >= sizeof(buf) - 1) log_w("JSON für %s abgeschnitten", c->getUUID().toString().c_str());
  c->setValue((const uint8_t*)buf, n);
}

static bool parseJson(NimBLECharacteristic* c, JsonDocument& doc, String& err) {
  NimBLEAttValue v = c->getValue();
  DeserializationError e = deserializeJson(doc, (const char*)v.data(), v.length());
  if (e) { err = String("JSON: ") + e.c_str(); return false; }
  if (!doc.is<JsonObject>()) { err = "JSON-Objekt erwartet"; return false; }
  return true;
}

// ---------- Server: Verbindungen und Kopplung ----------

class ServerCb : public NimBLEServerCallbacks {
  void onConnect(NimBLEServer*, NimBLEConnInfo& ci) override {
    log_i("BLE verbunden: %s", ci.getAddress().toString().c_str());
    NimBLEDevice::startAdvertising();  // weitere Handys zulassen
  }
  void onDisconnect(NimBLEServer*, NimBLEConnInfo&, int reason) override {
    log_i("BLE getrennt (%d)", reason);
    NimBLEDevice::startAdvertising();
  }
  void onAuthenticationComplete(NimBLEConnInfo& ci) override {
    // Neue Kopplungen nur im Kopplungsmodus (nach dem ersten Einschalten oder Taster 3 s).
    // Bereits gekoppelte Handys verbinden sich jederzeit.
    bool isNew = !ci.isBonded() || NimBLEDevice::getNumBonds() > knownBonds;
    if (!ci.isEncrypted() || (isNew && !blePairingActive())) {
      log_w("Kopplung abgelehnt: %s", ci.getIdAddress().toString().c_str());
      if (ci.isBonded()) NimBLEDevice::deleteBond(ci.getIdAddress());
      server->disconnect(ci.getConnHandle());
      return;
    }
    knownBonds = NimBLEDevice::getNumBonds();
    if (isNew) log_i("Neues Gerät gekoppelt: %s", ci.getIdAddress().toString().c_str());
  }
};
static ServerCb serverCb;

// ---------- Characteristics ----------

class StatusCb : public NimBLECharacteristicCallbacks {
  void onRead(NimBLECharacteristic* c, NimBLEConnInfo&) override {
    JsonDocument doc;
    controllerLock();
    controllerStatusJson(doc.to<JsonObject>());
    controllerUnlock();
    setJson(c, doc);
  }
};

class CommandCb : public NimBLECharacteristicCallbacks {
  void onWrite(NimBLECharacteristic* c, NimBLEConnInfo&) override {
    JsonDocument in, reply;
    String err;
    if (!parseJson(c, in, err)) {
      controllerLock();
      controllerSetLast("?", false, err);
      controllerUnlock();
      reply["ok"] = false;
      reply["err"] = err;
    } else {
      controllerLock();
      controllerCommand(in.as<JsonObjectConst>(), reply.to<JsonObject>());
      controllerUnlock();
    }
    // Lesen der Command-Characteristic liefert die Antwort auf den letzten Befehl
    setJson(c, reply);
  }
};

class ScheduleCb : public NimBLECharacteristicCallbacks {
  void onRead(NimBLECharacteristic* c, NimBLEConnInfo&) override {
    JsonDocument doc;
    controllerLock();
    scheduleToJson(doc.to<JsonObject>());
    controllerUnlock();
    setJson(c, doc);
  }
  void onWrite(NimBLECharacteristic* c, NimBLEConnInfo&) override {
    JsonDocument in;
    String err;
    bool ok = parseJson(c, in, err);
    controllerLock();
    if (ok) ok = controllerWriteSchedule(in.as<JsonObjectConst>(), err);
    controllerSetLast("schedule", ok, err);
    controllerUnlock();
  }
};

class HistoryCb : public NimBLECharacteristicCallbacks {
  void onRead(NimBLECharacteristic* c, NimBLEConnInfo&) override {
    JsonDocument doc;
    controllerLock();
    controllerHistoryJson(doc.to<JsonObject>());
    controllerUnlock();
    setJson(c, doc);
  }
};

class SettingsCb : public NimBLECharacteristicCallbacks {
  void onRead(NimBLECharacteristic* c, NimBLEConnInfo&) override {
    JsonDocument doc;
    controllerLock();
    deviceToJson(doc.to<JsonObject>());  // Passwörter werden nie zurückgegeben
    controllerUnlock();
    setJson(c, doc);
  }
  void onWrite(NimBLECharacteristic* c, NimBLEConnInfo&) override {
    JsonDocument in;
    String err;
    bool ok = parseJson(c, in, err);
    controllerLock();
    if (ok) ok = controllerWriteSettings(in.as<JsonObjectConst>(), err);
    controllerSetLast("settings", ok, err);
    controllerUnlock();
  }
};

static StatusCb statusCb;
static CommandCb commandCb;
static ScheduleCb scheduleCb;
static HistoryCb historyCb;
static SettingsCb settingsCb;

// Status-Notify trägt nur den Änderungszähler; die App liest danach den Status
static void onStateChanged() {
  if (!chStatus || !server || server->getConnectedCount() == 0) return;
  uint32_t u = controllerUpdateCounter();
  if (u == lastNotifiedCounter) return;
  lastNotifiedCounter = u;
  char buf[24];
  int n = snprintf(buf, sizeof(buf), "{\"u\":%lu}", (unsigned long)u);
  chStatus->notify((const uint8_t*)buf, n);
}

void bleBegin() {
  uint8_t mac[6];
  esp_read_mac(mac, ESP_MAC_BT);
  char name[24];
  snprintf(name, sizeof(name), "SmartGarden-%02X%02X", mac[4], mac[5]);
  deviceName = name;

  NimBLEDevice::init(name);
  NimBLEDevice::setMTU(517);
  // "Just Works" mit Bonding und Secure Connections (Protokoll v0.1)
  NimBLEDevice::setSecurityAuth(true, false, true);
  NimBLEDevice::setSecurityIOCap(BLE_HS_IO_NO_INPUT_OUTPUT);

  server = NimBLEDevice::createServer();
  server->setCallbacks(&serverCb, false);

  NimBLEService* svc = server->createService(SVC_UUID);
  chStatus = svc->createCharacteristic(UUID(2), NIMBLE_PROPERTY::READ | NIMBLE_PROPERTY::NOTIFY, MAX_JSON);
  chCommand = svc->createCharacteristic(UUID(3), NIMBLE_PROPERTY::READ | NIMBLE_PROPERTY::WRITE | NIMBLE_PROPERTY::WRITE_ENC, MAX_JSON);
  auto* chSchedule = svc->createCharacteristic(UUID(4), NIMBLE_PROPERTY::READ | NIMBLE_PROPERTY::WRITE | NIMBLE_PROPERTY::WRITE_ENC, MAX_JSON);
  auto* chHistory = svc->createCharacteristic(UUID(5), NIMBLE_PROPERTY::READ, MAX_JSON);
  auto* chSettings = svc->createCharacteristic(UUID(6), NIMBLE_PROPERTY::READ | NIMBLE_PROPERTY::READ_ENC | NIMBLE_PROPERTY::WRITE | NIMBLE_PROPERTY::WRITE_ENC, MAX_JSON);
  chStatus->setCallbacks(&statusCb);
  chCommand->setCallbacks(&commandCb);
  chSchedule->setCallbacks(&scheduleCb);
  chHistory->setCallbacks(&historyCb);
  chSettings->setCallbacks(&settingsCb);
  chCommand->setValue("{}");
  svc->start();

  // Device Information: Firmware-Version und Hardware-Variante
  NimBLEService* dis = server->createService("180A");
  dis->createCharacteristic("2A26", NIMBLE_PROPERTY::READ)->setValue(FW_VERSION);
  dis->createCharacteristic("2A24", NIMBLE_PROPERTY::READ)->setValue(HW_NAME);
  dis->createCharacteristic("2A29", NIMBLE_PROPERTY::READ)->setValue("Open Source Smart Garden");
  dis->start();

  // Werbung: Service-UUID im Advertising, Name in der Scan-Antwort (beides passt nicht in 31 Byte)
  NimBLEAdvertising* adv = NimBLEDevice::getAdvertising();
  NimBLEAdvertisementData advData, scanData;
  advData.setFlags(BLE_HS_ADV_F_DISC_GEN | BLE_HS_ADV_F_BREDR_UNSUP);
  advData.addServiceUUID(NimBLEUUID(SVC_UUID));
  scanData.setName(name);
  adv->setAdvertisementData(advData);
  adv->setScanResponseData(scanData);
  adv->start();

  // Ohne gekoppeltes Handy: Kopplungsmodus nach dem Einschalten für 5 min
  knownBonds = NimBLEDevice::getNumBonds();
  if (knownBonds == 0) bleStartPairing(300);

  controllerOnChange(onStateChanged);
  log_i("BLE bereit als %s", name);
}

void bleLoop() {}
