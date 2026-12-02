// Pflanzenpläne (assets/plans.json) und alles, was sich daraus berechnen lässt:
// Tag, Phase, Füllmengen, Dünger, Aufgaben. Füllmengen hängen von der Gartengröße ab:
// GN 1/6 (Kratky, ohne Pumpe) oder GN 1/2 (mit Pumpe).
import database from '../../assets/plans.json';
import { language, Language, litres, ml, t } from '../i18n';
import { LightSchedule, MINUTES_PER_DAY } from '../protocol';

export type Phase = 'keimung' | 'wachstum' | 'ernte';
export type WaterRule = 'touch' | 'gap1' | 'gap2';
export type Level = 'green' | 'yellow' | 'red';

export type Stage = {
  phase: Phase;
  weeks: number;
  lightHours: number;
  brightnessPct: number;
  strength: number;
  water: WaterRule;
};

export type Task = { id: string; day: number; title: string; detail: string };

export type Plan = {
  id: string;
  name: string;
  tagline: string;
  difficulty: 1 | 2;
  image: string;
  sowing: {
    medium: string;
    buy: string;
    seedsPerPot: string;
    depth: string;
    germinationDays: [number, number];
  };
  stages: Stage[];
  harvest: { fromDay: number; how: string };
  tasks?: { day: number; title: string; detail: string }[];
};

export type Range = { green: [number, number]; yellow: [number, number] };

export type TankSize = 'gn16' | 'gn12';

type Tank = {
  fill: Record<WaterRule, number>;
  fillHint: Record<WaterRule, string>;
  emptyAtLitres: number;
  pots: number;
};

type Database = {
  tanks: Record<TankSize, Tank>;
  fertiliser: { defaultMlPerLitre: number };
  ranges: { airTempC: Range; humidityPct: Range; waterTempC: Range };
  plans: Plan[];
  commonTasks: {
    start: { title: string; detail: string }[];
    germinated: { title: string; detail: string };
    thinOut: { title: string; detail: string };
    phaseChange: { title: string; detail: string };
    weeklyCheck: { title: string; detail: string };
  };
};

// Texte stehen in plans.json als { "de": …, "en": … }. localize() ersetzt
// jedes solche Paar durch den Text in der gewünschten Sprache.
export function localize(value: unknown, lang: Language): unknown {
  if (Array.isArray(value)) {
    return value.map((item) => localize(item, lang));
  }
  if (value !== null && typeof value === 'object') {
    const record = value as Record<string, unknown>;
    const keys = Object.keys(record);
    if (keys.length === 2 && typeof record.de === 'string' && typeof record.en === 'string') {
      return record[lang];
    }
    return Object.fromEntries(keys.map((key) => [key, localize(record[key], lang)]));
  }
  return value;
}

const cache = new Map<Language, Database>();

function db(): Database {
  const lang = language();
  let localized = cache.get(lang);
  if (!localized) {
    localized = localize(database, lang) as Database;
    cache.set(lang, localized);
  }
  return localized;
}

export function plans(): Plan[] {
  return db().plans;
}

// Gartengröße: Die große Version meldet im Status eine Pumpe (siehe useGarden).
let tankSize: TankSize = 'gn16';

export function setTankSize(size: TankSize) {
  tankSize = size;
}

export function currentTankSize(): TankSize {
  return tankSize;
}

export function isTankSize(value: unknown): value is TankSize {
  return value === 'gn16' || value === 'gn12';
}

// Zahlen ohne Text, unabhängig von der Sprache.
export function tank(): { fill: Record<WaterRule, number>; emptyAtLitres: number; pots: number } {
  const t = database.tanks[tankSize];
  return { fill: t.fill as Record<WaterRule, number>, emptyAtLitres: t.emptyAtLitres, pots: t.pots };
}
export const RANGES = database.ranges as unknown as Database['ranges'];
export const DEFAULT_DOSE_ML_PER_LITRE = database.fertiliser.defaultMlPerLitre;

export function fillHint(rule: WaterRule): string {
  return db().tanks[tankSize].fillHint[rule];
}

export function planById(id: string): Plan | undefined {
  return plans().find((plan) => plan.id === id);
}

export function phaseLabel(phase: Phase): string {
  return t(`phase_${phase}`);
}

// Tag 0 ist der Tag des Säens. Gezählt wird nach Kalendertagen in Ortszeit.
export function dayOf(startedAt: Date, now: Date): number {
  const start = new Date(startedAt.getFullYear(), startedAt.getMonth(), startedAt.getDate());
  const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
  return Math.max(0, Math.round((today.getTime() - start.getTime()) / 86_400_000));
}

export function totalDays(plan: Plan): number {
  return plan.stages.reduce((sum, stage) => sum + stage.weeks * 7, 0);
}

export type StageInfo = { stage: Stage; index: number; startDay: number; endDay: number };

// Nach dem letzten Abschnitt gilt dieser weiter (Dauerernte).
export function stageAt(plan: Plan, day: number): StageInfo {
  let start = 0;
  for (let index = 0; index < plan.stages.length; index++) {
    const stage = plan.stages[index];
    const end = start + stage.weeks * 7;
    if (day < end || index === plan.stages.length - 1) {
      return { stage, index, startDay: start, endDay: end };
    }
    start = end;
  }
  throw new Error('Plan ohne Abschnitte');
}

export function fillLitres(stage: Stage): number {
  return tank().fill[stage.water];
}

export function refillLitres(stage: Stage): number {
  const { fill: amounts, emptyAtLitres } = tank();
  return Math.max(0.1, Math.round((amounts[stage.water] - emptyAtLitres) * 10) / 10);
}

// Milliliter Dünger für eine Wassermenge bei der Stärke der Phase.
export function fertiliserMl(waterLitres: number, stage: Stage, doseMlPerLitre: number): number {
  return Math.round(waterLitres * doseMlPerLitre * stage.strength * 10) / 10;
}

// Licht, wie es der Plan für diese Phase will. Die Einschaltzeit des Nutzers
// bleibt, die Dauer kommt aus dem Plan.
export function plannedLight(stage: Stage, current: LightSchedule): LightSchedule {
  return {
    ...current,
    offMinute: (current.onMinute + Math.round(stage.lightHours * 60)) % MINUTES_PER_DAY,
    brightnessPct: stage.brightnessPct,
  };
}

export function lightMatches(a: LightSchedule, b: LightSchedule): boolean {
  return a.onMinute === b.onMinute && a.offMinute === b.offMinute && a.brightnessPct === b.brightnessPct;
}

export function assess(value: number, range: Range): Level {
  const within = ([low, high]: [number, number]) => value >= low && value <= high;
  return within(range.green) ? 'green' : within(range.yellow) ? 'yellow' : 'red';
}

function fill(text: string, values: Record<string, string | number>): string {
  return text.replace(/\{(\w+)\}/g, (match, name: string) =>
    name in values ? String(values[name]) : match,
  );
}

export function sowingText(plan: Plan): string {
  const s = plan.sowing;
  return t('sowing_text', { medium: s.medium, seeds: s.seedsPerPot, depth: s.depth });
}

// Alle Aufgaben eines Plans, nach Tag sortiert. Die IDs sind stabil, damit
// erledigte Aufgaben über App-Neustarts gemerkt werden.
export function tasksFor(plan: Plan, doseMlPerLitre: number): Task[] {
  const common = db().commonTasks;
  const first = plan.stages[0];
  const water = fillLitres(first);
  const values = {
    water: litres(water),
    fert: first.strength > 0 ? ml(fertiliserMl(water, first, doseMlPerLitre)) : t('fert_none'),
    sowing: sowingText(plan),
    maxDays: plan.sowing.germinationDays[1],
  };
  const tasks: Task[] = [];
  common.start.forEach((task, i) =>
    tasks.push({ id: `start-${i}`, day: 0, title: task.title, detail: fill(task.detail, values) }),
  );
  if (plan.id !== 'kresse') {
    tasks.push({
      id: 'germinated',
      day: plan.sowing.germinationDays[1],
      title: common.germinated.title,
      detail: fill(common.germinated.detail, values),
    });
    tasks.push({
      id: 'thin-out',
      day: plan.sowing.germinationDays[1] + 7,
      title: common.thinOut.title,
      detail: common.thinOut.detail,
    });
  }
  let day = 0;
  plan.stages.forEach((stage, index) => {
    if (index > 0) {
      tasks.push({
        id: `phase-${index}`,
        day,
        title: fill(common.phaseChange.title, { phase: phaseLabel(stage.phase) }),
        detail: fill(common.phaseChange.detail, { fillHint: fillHint(stage.water) }),
      });
    }
    day += stage.weeks * 7;
  });
  for (let week = 2; week * 7 < totalDays(plan); week++) {
    tasks.push({
      id: `check-${week}`,
      day: week * 7,
      title: common.weeklyCheck.title,
      detail: common.weeklyCheck.detail,
    });
  }
  if (plan.id !== 'kresse') {
    tasks.push({ id: 'harvest', day: plan.harvest.fromDay, title: t('harvest_first'), detail: plan.harvest.how });
  }
  (plan.tasks ?? []).forEach((task, i) => tasks.push({ id: `plan-${i}`, ...task }));
  return tasks
    .map((task, order) => ({ task, order }))
    .sort((a, b) => a.task.day - b.task.day || a.order - b.order)
    .map(({ task }) => task);
}

export function shoppingList(plan: Plan): string[] {
  const list = [
    t('shop_seeds', { name: plan.name }),
    t('shop_medium', { medium: plan.sowing.buy }),
  ];
  list.push(t('shop_baskets', { pots: tank().pots }));
  if (plan.stages.some((stage) => stage.strength > 0)) {
    list.push(t('shop_fertiliser'), t('shop_syringe'));
  }
  list.push(t('shop_jug'));
  return list;
}

export function difficultyLabel(plan: Plan): string {
  return plan.difficulty === 1 ? t('wizard_difficulty_1') : t('wizard_difficulty_2');
}
