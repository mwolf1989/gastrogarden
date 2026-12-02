/// Bluetooth-LE-Protokoll des Smart Garden (siehe docs/BLE-PROTOKOLL.md).
library;

const String serviceUuid = '6e7a0001-5347-4152-4445-4e0000000001';
const String statusUuid = '6e7a0002-5347-4152-4445-4e0000000001';
const String commandUuid = '6e7a0003-5347-4152-4445-4e0000000001';
const String scheduleUuid = '6e7a0004-5347-4152-4445-4e0000000001';
const String historyUuid = '6e7a0005-5347-4152-4445-4e0000000001';
const String settingsUuid = '6e7a0006-5347-4152-4445-4e0000000001';

/// Name-Präfix, mit dem das Gerät wirbt.
const String advertisedNamePrefix = 'SmartGarden';

/// Gewünschte MTU (Android). iOS handelt die MTU selbst aus.
const int requestedMtu = 512;
