// Simulierter Garten zum Ausprobieren ohne Hardware (Simulator, Emulator,
// Vorführung). Spricht dasselbe JSON wie die Firmware (firmware/docs/BLE.md).
import { FoundGarden, GardenConnection } from './ble';
import { t } from './i18n';
import {
  CHARACTERISTIC,
  clock,
  decodeJson,
  decodeSchedule,
  encodeJson,
  encodeSchedule,
  Schedule,
} from './protocol';

export const DEMO_GARDEN_ID = 'demo';

export function demoGarden(): FoundGarden {
  return { id: DEMO_GARDEN_ID, name: t('demo_name'), rssi: null };
}

const NOTIFY_INTERVAL_MS = 5000;
// Damit man den Hinweis zum Nachfüllen sieht: nach 40 s ist das Wasser
// eine Minute lang leer.
const WATER_EMPTY_FROM_MS = 40_000;
const WATER_EMPTY_UNTIL_MS = 100_000;

export async function connectToDemoGarden(): Promise<GardenConnection> {
  const connectedAt = Date.now();
  let schedule: Schedule = {
    light: { onMinute: 7 * 60, offMinute: 21 * 60, brightnessPct: 60, sunriseMin: 15 },
    alertMaxTempC: 32,
  };
  let manual: { on: boolean; brightnessPct: number } | null = null;
  let lastResult: Record<string, unknown> = { cmd: 'time', ok: true };
  let deviceTime = 0;
  let counter = 0;
  const listeners = new Set<(value: Uint8Array) => void>();
  const disconnectListeners = new Set<() => void>();
  const timers = new Set<ReturnType<typeof setInterval>>();

  const notify = () => {
    counter += 1;
    listeners.forEach((listener) => listener(encodeJson({ u: counter })));
  };

  const lightOnNow = () => {
    const now = new Date();
    const minute = now.getHours() * 60 + now.getMinutes();
    const { onMinute, offMinute } = schedule.light;
    return onMinute <= offMinute ? minute >= onMinute && minute < offMinute : minute >= onMinute || minute < offMinute;
  };

  const status = () => {
    const elapsed = Date.now() - connectedAt;
    const waterOk = elapsed < WATER_EMPTY_FROM_MS || elapsed > WATER_EMPTY_UNTIL_MS;
    const on = manual ? manual.on : lightOnNow();
    const brightness = manual ? manual.brightnessPct : schedule.light.brightnessPct;
    return {
      u: counter,
      fw: '0.1.0-demo',
      up: Math.floor(elapsed / 1000) + 86400,
      t: deviceTime ? deviceTime + Math.floor(elapsed / 1000) : 0,
      s: {
        air_temp_c: Math.round((22 + Math.random() * 0.6 + (on ? 1 : 0)) * 10) / 10,
        humidity_pct: Math.round(55 + Math.random() * 3),
        water_ok: waterOk,
        water_level_pct: null,
        water_temp_c: Math.round((19.5 + Math.random() * 0.3) * 10) / 10,
        light_lux: null,
      },
      light: {
        on: on && brightness > 0,
        brightness_pct: brightness,
        channels_pct: [brightness],
        mode: manual ? 'manual' : 'auto',
      },
      alerts: [...(waterOk ? [] : ['water_low']), ...(deviceTime ? [] : ['time_not_set'])],
      last: lastResult,
    };
  };

  const handleCommand = (cmd: Record<string, unknown>) => {
    switch (cmd.cmd) {
      case 'time':
        deviceTime = Number(cmd.epoch) - Math.floor((Date.now() - connectedAt) / 1000);
        break;
      case 'light':
        if (cmd.mode === 'auto') {
          manual = null;
        } else {
          manual = {
            on: typeof cmd.on === 'boolean' ? cmd.on : (manual?.on ?? lightOnNow()),
            brightnessPct:
              typeof cmd.brightness_pct === 'number'
                ? cmd.brightness_pct
                : (manual?.brightnessPct ?? schedule.light.brightnessPct),
          };
        }
        break;
      default:
        lastResult = { cmd: String(cmd.cmd), ok: false, err: 'unbekannter Befehl' };
        return;
    }
    lastResult = { cmd: String(cmd.cmd), ok: true };
  };

  return {
    async read(characteristic) {
      switch (characteristic) {
        case CHARACTERISTIC.status:
          return encodeJson(status());
        case CHARACTERISTIC.command:
          return encodeJson(lastResult);
        case CHARACTERISTIC.schedule:
          return encodeJson({
            ...encodeSchedule(schedule),
            pump: { interval_min: 0, duration_s: 0 },
          });
        case CHARACTERISTIC.settings:
          return encodeJson({ name: t('demo_name'), plant_profile: '', wifi_ssid: '' });
        default:
          return encodeJson({});
      }
    },
    async write(characteristic, value) {
      const json = decodeJson(value);
      if (characteristic === CHARACTERISTIC.command) {
        handleCommand(json);
      } else if (characteristic === CHARACTERISTIC.schedule) {
        const merged = decodeSchedule({
          light: {
            on: clock(schedule.light.onMinute),
            off: clock(schedule.light.offMinute),
            brightness_pct: schedule.light.brightnessPct,
            sunrise_min: schedule.light.sunriseMin,
            ...(json.light as object),
          },
          alerts: { max_temp_c: schedule.alertMaxTempC, ...(json.alerts as object) },
        });
        schedule = merged;
        manual = null;
        lastResult = { cmd: 'schedule', ok: true };
      }
      setTimeout(notify, 50);
    },
    monitor(characteristic, onValue) {
      if (characteristic !== CHARACTERISTIC.status) {
        return () => {};
      }
      listeners.add(onValue);
      const timer = setInterval(notify, NOTIFY_INTERVAL_MS);
      timers.add(timer);
      return () => {
        listeners.delete(onValue);
        clearInterval(timer);
        timers.delete(timer);
      };
    },
    onDisconnected(listener) {
      disconnectListeners.add(listener);
      return () => disconnectListeners.delete(listener);
    },
    async disconnect() {
      timers.forEach(clearInterval);
      timers.clear();
      listeners.clear();
      disconnectListeners.forEach((listener) => listener());
    },
  };
}
