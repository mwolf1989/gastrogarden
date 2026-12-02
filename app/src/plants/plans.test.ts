import assert from 'node:assert/strict';
import { test } from 'node:test';

import { setLanguage } from '../i18n';

import { DEFAULT_SCHEDULE } from '../protocol';
import {
  dayOf,
  fertiliserMl,
  planById,
  plannedLight,
  plans,
  refillLitres,
  setTankSize,
  shoppingList,
  stageAt,
  tasksFor,
  totalDays,
} from './plans';


setLanguage('de');
const basil = planById('basilikum')!;

test('alle Pläne sind vollständig', () => {
  assert.ok(plans().length >= 6);
  for (const plan of plans()) {
    assert.ok(plan.stages.length > 0, plan.id);
    assert.ok(plan.harvest.fromDay <= totalDays(plan), plan.id);
    for (const task of tasksFor(plan, 2)) {
      assert.doesNotMatch(task.detail + task.title, /\{\w+\}/, `${plan.id}: ${task.id}`);
    }
  }
});

test('Tage zählen nach Kalendertagen', () => {
  assert.equal(dayOf(new Date(2026, 11, 1, 23, 0), new Date(2026, 11, 2, 1, 0)), 1);
  assert.equal(dayOf(new Date(2026, 11, 2, 8, 0), new Date(2026, 11, 2, 20, 0)), 0);
});

test('Phasen von Basilikum', () => {
  assert.equal(stageAt(basil, 0).stage.phase, 'keimung');
  assert.equal(stageAt(basil, 13).stage.phase, 'keimung');
  assert.equal(stageAt(basil, 14).stage.phase, 'wachstum');
  assert.equal(stageAt(basil, 35).stage.phase, 'ernte');
  assert.equal(stageAt(basil, 500).stage.phase, 'ernte');
});

test('Dünger und Nachfüllmenge', () => {
  const growth = stageAt(basil, 20).stage;
  assert.equal(refillLitres(growth), 0.5);
  // 0,5 l × 2 ml/l × 0,75
  assert.equal(fertiliserMl(refillLitres(growth), growth, 2), 0.8);
});

test('Licht nach Plan behält die Einschaltzeit', () => {
  const light = plannedLight(stageAt(basil, 0).stage, { ...DEFAULT_SCHEDULE.light, onMinute: 6 * 60 });
  assert.equal(light.onMinute, 6 * 60);
  assert.equal(light.offMinute, 22 * 60);
  assert.equal(light.brightnessPct, 60);
});

test('Aufgaben von Basilikum', () => {
  const tasks = tasksFor(basil, 2);
  const ids = tasks.map((task) => task.id);
  assert.deepEqual(ids.slice(0, 4), ['start-0', 'start-1', 'start-2', 'start-3']);
  assert.ok(ids.includes('germinated'));
  assert.ok(ids.includes('phase-1'));
  assert.ok(ids.includes('harvest'));
  assert.equal(new Set(ids).size, ids.length);
  assert.match(tasks[0].detail, /1,1 l Leitungswasser einfüllen und 0,6 ml Dünger/);
});

test('alle säen in Kokos-Quelltöpfe, Kresse ohne Dünger', () => {
  for (const plan of plans()) {
    assert.match(shoppingList(plan).join(' '), /Kokos-Quelltöpfe/, plan.id);
    assert.doesNotMatch(JSON.stringify(tasksFor(plan, 2)), /Steinwolle|Würfel/, plan.id);
  }
  const cress = planById('kresse')!;
  const tasks = tasksFor(cress, 2);
  assert.match(tasks[0].detail, /keinen Dünger/);
  assert.ok(!shoppingList(cress).some((item) => item.includes('Dünger')));
});

test('große Version GN 1/2: mehr Wasser, acht Körbe', () => {
  setTankSize('gn12');
  try {
    const growth = basil.stages[1];
    assert.equal(refillLitres(growth), 4);
    assert.match(shoppingList(basil).join(' '), /8 Pflanzkörbe/);
    assert.match(tasksFor(basil, 2)[0].detail, /7 l Leitungswasser/);
  } finally {
    setTankSize('gn16');
  }
  assert.match(shoppingList(basil).join(' '), /2 Pflanzkörbe/);
});
