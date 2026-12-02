#pragma once
// BLE-GATT-Server nach docs/BLE.md (abgestimmt mit dem App-Thread)
#include <Arduino.h>

void bleBegin();
void bleLoop();
void bleStartPairing(uint32_t seconds);  // neue Geräte dürfen sich koppeln
bool blePairingActive();
void bleClearBonds();
