import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  decodeJson,
  decodeSchedule,
  decodeStatus,
  encodeJson,
  encodeSchedule,
  posixTz,
  utf8Decode,
  utf8Encode,
} from './protocol';

// Europe/Berlin 2026: Sommerzeit 29.03. 01:00 UTC bis 25.10. 01:00 UTC.
const berlin = (utc: Date) =>
  utc >= new Date(Date.UTC(2026, 2, 29, 1)) && utc < new Date(Date.UTC(2026, 9, 25, 1)) ? 120 : 60;
// America/New_York 2026: 08.03. 07:00 UTC bis 01.11. 06:00 UTC.
const newYork = (utc: Date) =>
  utc >= new Date(Date.UTC(2026, 2, 8, 7)) && utc < new Date(Date.UTC(2026, 10, 1, 6)) ? -240 : -300;

test('POSIX-TZ Berlin', () => {
  assert.equal(posixTz(2026, berlin), '<+01>-1<+02>-2,M3.5.0/2,M10.5.0/3');
});

test('POSIX-TZ New York', () => {
  assert.equal(posixTz(2026, newYork), '<-05>5<-04>4,M3.2.0/2,M11.1.0/2');
});

test('POSIX-TZ ohne Sommerzeit', () => {
  assert.equal(posixTz(2026, () => 330), '<+0530>-5:30');
});

test('Pumpe nur bei der großen Version', () => {
  const big = decodeStatus({
    fw: '0.1.0',
    pump: { on: false, mode: 'auto', next_s: 1200, blocked: 'night' },
  });
  assert.deepEqual(big.pump, { on: false, mode: 'auto', nextS: 1200, blocked: 'night' });
  assert.equal(decodeStatus({ fw: '0.1.0' }).pump, null);
});

test('UTF-8 hin und zurück', () => {
  const text = 'Grüße, 22 °C 🌱';
  assert.equal(utf8Decode(utf8Encode(text)), text);
  assert.deepEqual(Array.from(utf8Encode('ü')), [0xc3, 0xbc]);
});

test('Status der Firmware lesen', () => {
  const status = decodeStatus(
    decodeJson(
      encodeJson({
        u: 17,
        fw: '0.1.0',
        up: 12345,
        t: 1764702240,
        s: { air_temp_c: 22.4, humidity_pct: 58, water_ok: false, water_level_pct: null, water_temp_c: 19.8 },
        light: { on: true, brightness_pct: 80, channels_pct: [80], mode: 'auto' },
        alerts: ['water_low'],
        last: { cmd: 'light', ok: true },
      }),
    ),
  );
  assert.equal(status.sensors.waterOk, false);
  assert.equal(status.sensors.airTempC, 22.4);
  assert.equal(status.deviceTime?.getTime(), 1764702240_000);
  assert.deepEqual(status.last, { cmd: 'light', ok: true, err: undefined });
});

test('Uhr nicht gestellt und fehlende Sensoren', () => {
  const status = decodeStatus({ t: 0, s: {} });
  assert.equal(status.deviceTime, null);
  assert.equal(status.sensors.waterOk, null);
  assert.equal(status.sensors.humidityPct, null);
});

test('Zeitplan hin und zurück, Licht über Mitternacht', () => {
  const schedule = decodeSchedule({
    light: { on: '20:00', off: '04:30', brightness_pct: 60, sunrise_min: 10 },
    pump: { interval_min: 120 },
    alerts: { max_temp_c: 30 },
  });
  assert.equal(schedule.light.onMinute, 20 * 60);
  assert.equal(schedule.light.offMinute, 4 * 60 + 30);
  assert.deepEqual(decodeSchedule(encodeSchedule(schedule)), schedule);
  assert.equal(encodeSchedule(schedule).pump, undefined);
});
