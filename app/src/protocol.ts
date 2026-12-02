// Bluetooth-Protokoll des Gartens. Maßgeblich: firmware/docs/BLE.md.
// Alle Werte sind UTF-8-JSON; Notifications tragen nur einen Zähler.
import { t } from './i18n';

export const SERVICE_UUID = '6e7a0001-5347-4152-4445-4e0000000001';

export const CHARACTERISTIC = {
  status: '6e7a0002-5347-4152-4445-4e0000000001',
  command: '6e7a0003-5347-4152-4445-4e0000000001',
  schedule: '6e7a0004-5347-4152-4445-4e0000000001',
  history: '6e7a0005-5347-4152-4445-4e0000000001',
  settings: '6e7a0006-5347-4152-4445-4e0000000001',
} as const;

export type Mode = 'auto' | 'manual';

export type Sensors = {
  airTempC: number | null;
  humidityPct: number | null;
  waterTempC: number | null;
  // Schwimmer: true = Wasser da, false = leer, null = kein Sensor.
  waterOk: boolean | null;
};

// Nur die große Version (GN 1/2) hat eine Pumpe; bei der kleinen fehlt "pump" im Status.
export type PumpStatus = {
  on: boolean;
  mode: Mode;
  nextS: number | null;
  // Warum die Pumpe gerade nicht laufen darf: Wasser leer, Nachtruhe, Plan aus.
  blocked: 'water_low' | 'night' | 'off' | null;
};

export type CommandResult = { cmd: string; ok: boolean; err?: string };

export type GardenStatus = {
  firmware: string;
  uptimeS: number;
  // Uhrzeit des Geräts, null = nicht gestellt.
  deviceTime: Date | null;
  sensors: Sensors;
  light: { on: boolean; brightnessPct: number; mode: Mode };
  pump: PumpStatus | null;
  alerts: string[];
  last: CommandResult | null;
};

export type LightSchedule = {
  onMinute: number; // Minuten seit Mitternacht
  offMinute: number;
  brightnessPct: number;
  sunriseMin: number;
};

export type Schedule = {
  light: LightSchedule;
  alertMaxTempC: number;
};

export const MINUTES_PER_DAY = 24 * 60;

// --- UTF-8 und JSON ---------------------------------------------------------

export function utf8Encode(text: string): Uint8Array {
  const bytes: number[] = [];
  for (const char of text) {
    let code = char.codePointAt(0)!;
    if (code < 0x80) {
      bytes.push(code);
    } else if (code < 0x800) {
      bytes.push(0xc0 | (code >> 6), 0x80 | (code & 63));
    } else if (code < 0x10000) {
      bytes.push(0xe0 | (code >> 12), 0x80 | ((code >> 6) & 63), 0x80 | (code & 63));
    } else {
      code = Math.min(code, 0x10ffff);
      bytes.push(
        0xf0 | (code >> 18),
        0x80 | ((code >> 12) & 63),
        0x80 | ((code >> 6) & 63),
        0x80 | (code & 63),
      );
    }
  }
  return Uint8Array.from(bytes);
}

export function utf8Decode(bytes: Uint8Array): string {
  let text = '';
  for (let i = 0; i < bytes.length; ) {
    const b = bytes[i];
    let code: number;
    if (b < 0x80) {
      code = b;
      i += 1;
    } else if (b >= 0xf0) {
      code = ((b & 7) << 18) | ((bytes[i + 1] & 63) << 12) | ((bytes[i + 2] & 63) << 6) | (bytes[i + 3] & 63);
      i += 4;
    } else if (b >= 0xe0) {
      code = ((b & 15) << 12) | ((bytes[i + 1] & 63) << 6) | (bytes[i + 2] & 63);
      i += 3;
    } else {
      code = ((b & 31) << 6) | (bytes[i + 1] & 63);
      i += 2;
    }
    text += String.fromCodePoint(code);
  }
  return text;
}

type Json = Record<string, unknown>;

export function decodeJson(bytes: Uint8Array): Json {
  const value: unknown = JSON.parse(utf8Decode(bytes));
  if (typeof value !== 'object' || value === null || Array.isArray(value)) {
    throw new Error(t('error_no_json'));
  }
  return value as Json;
}

export function encodeJson(value: unknown): Uint8Array {
  return utf8Encode(JSON.stringify(value));
}

const num = (value: unknown): number | null =>
  typeof value === 'number' && Number.isFinite(value) ? value : null;
const obj = (value: unknown): Json =>
  typeof value === 'object' && value !== null && !Array.isArray(value) ? (value as Json) : {};

// --- Status -------------------------------------------------------------------

export function decodeStatus(json: Json): GardenStatus {
  const s = obj(json.s);
  const light = obj(json.light);
  const last = obj(json.last);
  const pump = typeof json.pump === 'object' && json.pump !== null ? obj(json.pump) : null;
  const blocked = pump?.blocked;
  const time = num(json.t) ?? 0;
  // Ältere Entwürfe meldeten water_empty statt water_ok.
  const waterOk =
    typeof s.water_ok === 'boolean'
      ? s.water_ok
      : typeof s.water_empty === 'boolean'
        ? !s.water_empty
        : null;
  return {
    firmware: String(json.fw ?? '?'),
    uptimeS: num(json.up) ?? 0,
    deviceTime: time > 0 ? new Date(time * 1000) : null,
    sensors: {
      airTempC: num(s.air_temp_c),
      humidityPct: num(s.humidity_pct),
      waterTempC: num(s.water_temp_c),
      waterOk,
    },
    light: {
      on: light.on === true,
      brightnessPct: num(light.brightness_pct) ?? 0,
      mode: light.mode === 'manual' ? 'manual' : 'auto',
    },
    pump: pump
      ? {
          on: pump.on === true,
          mode: pump.mode === 'manual' ? 'manual' : 'auto',
          nextS: num(pump.next_s),
          blocked: blocked === 'water_low' || blocked === 'night' || blocked === 'off' ? blocked : null,
        }
      : null,
    alerts: Array.isArray(json.alerts) ? json.alerts.map(String) : [],
    last: typeof last.cmd === 'string' ? { cmd: last.cmd, ok: last.ok === true, err: last.err as string | undefined } : null,
  };
}

// --- Zeitplan -----------------------------------------------------------------

export function parseClock(value: unknown, fallback: number): number {
  const match = /^(\d{1,2}):(\d{2})$/.exec(String(value ?? ''));
  if (!match) {
    return fallback;
  }
  return (Number(match[1]) * 60 + Number(match[2])) % MINUTES_PER_DAY;
}

export function clock(minuteOfDay: number): string {
  const m = ((minuteOfDay % MINUTES_PER_DAY) + MINUTES_PER_DAY) % MINUTES_PER_DAY;
  return `${String(Math.floor(m / 60)).padStart(2, '0')}:${String(m % 60).padStart(2, '0')}`;
}

export const DEFAULT_SCHEDULE: Schedule = {
  light: { onMinute: 7 * 60, offMinute: 21 * 60, brightnessPct: 80, sunriseMin: 15 },
  alertMaxTempC: 32,
};

export function decodeSchedule(json: Json): Schedule {
  const light = obj(json.light);
  const alerts = obj(json.alerts);
  const d = DEFAULT_SCHEDULE;
  return {
    light: {
      onMinute: parseClock(light.on, d.light.onMinute),
      offMinute: parseClock(light.off, d.light.offMinute),
      brightnessPct: num(light.brightness_pct) ?? d.light.brightnessPct,
      sunriseMin: num(light.sunrise_min) ?? d.light.sunriseMin,
    },
    alertMaxTempC: num(alerts.max_temp_c) ?? d.alertMaxTempC,
  };
}

// Teil-Update: nur Licht und Temperaturwarnung, Pumpe/Lüfter bleiben unberührt.
export function encodeSchedule(schedule: Schedule): Json {
  return {
    light: {
      on: clock(schedule.light.onMinute),
      off: clock(schedule.light.offMinute),
      brightness_pct: Math.round(schedule.light.brightnessPct),
      sunrise_min: Math.round(schedule.light.sunriseMin),
    },
    alerts: { max_temp_c: schedule.alertMaxTempC },
  };
}

export function lightHours(light: LightSchedule): number {
  const diff = (light.offMinute - light.onMinute + MINUTES_PER_DAY) % MINUTES_PER_DAY;
  return diff / 60;
}

// --- Uhrzeit ------------------------------------------------------------------

type OffsetAt = (utc: Date) => number; // Minuten östlich von UTC

const localOffset: OffsetAt = (utc) => -utc.getTimezoneOffset();

const two = (v: number) => String(v).padStart(2, '0');

function tzName(offset: number): string {
  const a = Math.abs(offset);
  return `<${offset < 0 ? '-' : '+'}${two(Math.floor(a / 60))}${a % 60 ? two(a % 60) : ''}>`;
}

// POSIX zählt westlich von UTC positiv.
function posixOffset(offset: number): string {
  const m = -offset;
  const a = Math.abs(m);
  return `${m < 0 ? '-' : ''}${Math.floor(a / 60)}${a % 60 ? `:${two(a % 60)}` : ''}`;
}

// wall: Ortszeit vor der Umstellung, in UTC-Feldern abgelegt.
function rule(wall: Date): string {
  const day = wall.getUTCDate();
  const daysInMonth = new Date(Date.UTC(wall.getUTCFullYear(), wall.getUTCMonth() + 1, 0)).getUTCDate();
  const week = day + 7 > daysInMonth ? 5 : Math.floor((day - 1) / 7) + 1;
  const minute = wall.getUTCMinutes();
  const time = minute ? `${wall.getUTCHours()}:${two(minute)}` : `${wall.getUTCHours()}`;
  return `M${wall.getUTCMonth() + 1}.${week}.${wall.getUTCDay()}/${time}`;
}

// POSIX-TZ-String der Handy-Zeitzone mit Sommerzeitregel, damit das Gerät
// selbst umstellt, auch wenn das Handy wochenlang nicht verbunden ist.
export function posixTz(year = new Date().getFullYear(), offsetAt: OffsetAt = localOffset): string {
  const hour = 3600_000;
  const transitions: { wall: Date; to: number }[] = [];
  let t = Date.UTC(year, 0, 1);
  const end = Date.UTC(year + 1, 0, 1);
  let prev = offsetAt(new Date(t));
  for (; t < end; t += hour) {
    const next = offsetAt(new Date(t + hour));
    if (next !== prev) {
      let exact = t;
      while (offsetAt(new Date(exact)) === prev) {
        exact += 15 * 60_000;
      }
      transitions.push({ wall: new Date(exact + prev * 60_000), to: next });
      prev = next;
    }
  }
  const jan = offsetAt(new Date(Date.UTC(year, 0, 1)));
  if (transitions.length !== 2) {
    return `${tzName(jan)}${posixOffset(jan)}`;
  }
  const [a, b] = transitions;
  const toDst = a.to > b.to ? a : b;
  const toStd = toDst === a ? b : a;
  return (
    `${tzName(toStd.to)}${posixOffset(toStd.to)}${tzName(toDst.to)}${posixOffset(toDst.to)}` +
    `,${rule(toDst.wall)},${rule(toStd.wall)}`
  );
}

export function timeCommand(now = new Date()): Json {
  return { cmd: 'time', epoch: Math.floor(now.getTime() / 1000), tz: posixTz(now.getFullYear()) };
}
