#pragma once
// Optional: WLAN für NTP-Zeit und MQTT/Home Assistant. Ohne WLAN-Daten bleibt das Funkmodul aus.
void netBegin();
void netLoop();
void netReconfigure();  // nach Änderung von WLAN/MQTT-Einstellungen
