import assert from 'node:assert/strict';
import { test } from 'node:test';

import database from '../assets/plans.json';
import { decimal, KEYS, languageOf, litres, placeholders, setLanguage, t } from './i18n';
import { plans, sowingText, tasksFor } from './plants/plans';

test('Sprache folgt dem Handy', () => {
  assert.equal(languageOf('de-DE'), 'de');
  assert.equal(languageOf('de-AT'), 'de');
  assert.equal(languageOf('en-US'), 'en');
  assert.equal(languageOf('fr-FR'), 'en');
});

test('beide Sprachen haben dieselben Platzhalter', () => {
  for (const key of KEYS) {
    assert.deepEqual(placeholders('en', key), placeholders('de', key), key);
  }
});

test('jeder Text in plans.json gibt es auf Deutsch und Englisch', () => {
  const walk = (value: unknown, path: string) => {
    if (Array.isArray(value)) {
      value.forEach((item, i) => walk(item, `${path}[${i}]`));
    } else if (value !== null && typeof value === 'object') {
      const record = value as Record<string, unknown>;
      if ('de' in record || 'en' in record) {
        assert.deepEqual(Object.keys(record).sort(), ['de', 'en'], path);
        assert.ok(String(record.de).trim() && String(record.en).trim(), path);
        const vars = (text: unknown) => [...String(text).matchAll(/\{(\w+)\}/g)].map((m) => m[1]).sort();
        assert.deepEqual(vars(record.en), vars(record.de), path);
        return;
      }
      for (const [key, child] of Object.entries(record)) {
        if (!key.startsWith('_') && typeof child === 'string' && !['id', 'image', 'phase', 'water'].includes(key)) {
          assert.fail(`${path}.${key} ist nur einsprachig`);
        }
        walk(child, `${path}.${key}`);
      }
    }
  };
  walk(database, 'plans.json');
});

test('Englisch: Pläne, Aufgaben und Zahlen', () => {
  setLanguage('en');
  try {
    const basil = plans().find((plan) => plan.id === 'basilikum')!;
    assert.equal(basil.name, 'Basil');
    assert.match(sowingText(basil), /^Coir pellet.*Per pot: 4 to 5 seeds/);
    const tasks = tasksFor(basil, 2);
    assert.equal(tasks[0].title, 'Prepare the container');
    assert.match(tasks[0].detail, /1\.1 l of tap water, add 0\.6 ml fertiliser/);
    assert.ok(tasks.some((task) => task.title === 'New phase: Growth'));
    assert.equal(decimal(1.5), '1.5');
    assert.equal(litres(0.75), '0.75 l');
    assert.equal(t('plant_day', { day: 3, phase: t('phase_keimung') }), 'Day 3 · Germination');
  } finally {
    setLanguage('de');
  }
  assert.equal(decimal(1.5), '1,5');
  assert.equal(plans()[0].name, 'Kresse');
});
