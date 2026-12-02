import assert from 'node:assert/strict';
import { test } from 'node:test';

import { setLanguage } from '../i18n';

import { DEFAULT_SCHEDULE, decodeStatus, GardenStatus } from '../protocol';
import { careAdvice, Growing, upcomingTasks } from './advice';
import { planById, plannedLight, stageAt } from './plans';


setLanguage('de');
const now = new Date(2026, 11, 2, 12);
const daysAgo = (days: number) => new Date(2026, 11, 2 - days, 9);

function status(change: Record<string, unknown> = {}): GardenStatus {
  return decodeStatus({
    fw: '0.1.0',
    t: 1764702240,
    s: { air_temp_c: 22, humidity_pct: 55, water_temp_c: 19, water_ok: true, ...change },
    light: { on: true, brightness_pct: 80, mode: 'auto' },
    alerts: [],
  });
}

const basil = planById('basilikum')!;
const allStartDone = ['start-0', 'start-1', 'start-2', 'start-3'];

function growing(days: number, done: string[] = allStartDone): Growing {
  return { plan: basil, startedAt: daysAgo(days), doneTaskIds: done, doseMlPerLitre: 2 };
}

const lightFor = (days: number) => plannedLight(stageAt(basil, days).stage, DEFAULT_SCHEDULE.light);

test('ohne Pflanze nur Klima', () => {
  assert.deepEqual(careAdvice({ growing: null, status: status(), light: null, now }), []);
  const cold = careAdvice({ growing: null, status: status({ air_temp_c: 12 }), light: null, now });
  assert.equal(cold[0].id, 'air-temp');
  assert.equal(cold[0].urgency, 'now');
});

test('Starttag zeigt offene Startaufgaben', () => {
  const items = careAdvice({ growing: growing(0, []), status: status(), light: lightFor(0), now });
  assert.deepEqual(
    items.map((item) => item.id),
    ['task-start-0', 'task-start-1', 'task-start-2', 'task-start-3'],
  );
});

test('Wasser leer: Mengen für die aktuelle Phase', () => {
  const items = careAdvice({ growing: growing(20, [...allStartDone, 'germinated', 'thin-out', 'phase-1', 'check-2']), status: status({ water_ok: false }), light: lightFor(20), now });
  assert.equal(items[0].id, 'refill');
  assert.match(items[0].text, /0,5 l Leitungswasser mit 0,8 ml Dünger/);
});

test('überfällige Aufgabe ist dringend', () => {
  const items = careAdvice({ growing: growing(12), status: status(), light: lightFor(12), now });
  const germinated = items.find((item) => item.id === 'task-germinated')!;
  assert.equal(germinated.urgency, 'now');
  assert.equal(germinated.overdueDays, 2);
});

test('falsches Licht mit Knopf zum Anpassen', () => {
  const items = careAdvice({
    growing: growing(20, [...allStartDone, 'germinated', 'thin-out', 'phase-1', 'check-2']),
    status: status(),
    light: lightFor(0),
    now,
  });
  const light = items.find((item) => item.id === 'light')!;
  assert.equal(light.action?.kind, 'fixLight');
  assert.match(light.text, /Phase Wachstum braucht Basilikum 16 h Licht bei 100 %/);
});

test('Erinnerungen nur für künftige offene Aufgaben', () => {
  const upcoming = upcomingTasks(growing(10), now);
  assert.ok(upcoming.every((task) => task.day > 10));
  assert.ok(upcoming.some((task) => task.id === 'phase-1'));
});
