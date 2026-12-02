// "Was ist zu tun?": leitet aus Plan, Tag, Messwerten und Zeitplan ab, was
// der Gärtner jetzt tun soll. Ein Eintrag pro Handlung, die dringendsten oben.
import { decimal, litres, ml, t } from '../i18n';
import { GardenStatus, LightSchedule, lightHours } from '../protocol';
import {
  assess,
  dayOf,
  fertiliserMl,
  lightMatches,
  Plan,
  phaseLabel,
  plannedLight,
  RANGES,
  refillLitres,
  stageAt,
  TANK,
  tasksFor,
} from './plans';

export type Urgency = 'now' | 'soon' | 'info';

export type AdviceItem = {
  id: string;
  urgency: Urgency;
  title?: string;
  text: string;
  // Was der Knopf am Eintrag tut.
  action?: { kind: 'done'; taskId: string } | { kind: 'fixLight'; light: LightSchedule };
  overdueDays?: number;
};

export type Growing = {
  plan: Plan;
  startedAt: Date;
  doneTaskIds: string[];
  doseMlPerLitre: number;
};

const ORDER: Record<Urgency, number> = { now: 0, soon: 1, info: 2 };

function climateAdvice(status: GardenStatus): AdviceItem[] {
  const items: AdviceItem[] = [];
  const { airTempC, humidityPct, waterTempC } = status.sensors;
  const unit = (v: number, u: string) => `${decimal(v)} ${u}`;
  if (airTempC !== null) {
    const level = assess(airTempC, RANGES.airTempC);
    if (level !== 'green') {
      const cold = airTempC < RANGES.airTempC.green[0];
      items.push({
        id: 'air-temp',
        urgency: level === 'red' ? 'now' : 'soon',
        text: t(cold ? 'air_too_cold' : 'air_too_warm', { value: unit(airTempC, '°C') }),
      });
    }
  }
  if (humidityPct !== null) {
    const level = assess(humidityPct, RANGES.humidityPct);
    if (level !== 'green') {
      const low = humidityPct < RANGES.humidityPct.green[0];
      items.push({
        id: 'humidity',
        urgency: level === 'red' && !low ? 'soon' : 'info',
        text: t(low ? 'humidity_low' : 'humidity_high', { value: unit(humidityPct, '%') }),
      });
    }
  }
  if (waterTempC !== null && waterTempC > RANGES.waterTempC.green[1]) {
    items.push({
      id: 'water-temp',
      urgency: assess(waterTempC, RANGES.waterTempC) === 'red' ? 'now' : 'soon',
      text: t('water_too_warm', { value: unit(waterTempC, '°C') }),
    });
  }
  return items;
}

export function careAdvice(input: {
  growing: Growing | null;
  status: GardenStatus | null;
  light: LightSchedule | null;
  now: Date;
}): AdviceItem[] {
  const { growing, status, light, now } = input;
  const items: AdviceItem[] = [];

  if (status?.alerts.includes('time_not_set')) {
    items.push({ id: 'time', urgency: 'now', text: t('time_not_set') });
  }
  if (status?.alerts.includes('sensor_error')) {
    items.push({ id: 'sensor', urgency: 'soon', text: t('sensor_error') });
  }

  if (growing) {
    const { plan, startedAt, doneTaskIds, doseMlPerLitre } = growing;
    const day = dayOf(startedAt, now);
    const { stage } = stageAt(plan, day);

    if (status?.sensors.waterOk === false) {
      const water = refillLitres(stage);
      const fert = fertiliserMl(water, stage, doseMlPerLitre);
      items.push({
        id: 'refill',
        urgency: 'now',
        text:
          fert > 0
            ? t('refill_now', { water: litres(water), fert: ml(fert), fillHint: TANK.fillHint[stage.water] })
            : t('refill_now_plain', { water: litres(water), fillHint: TANK.fillHint[stage.water] }),
      });
    }

    for (const task of tasksFor(plan, doseMlPerLitre)) {
      if (task.day > day || doneTaskIds.includes(task.id)) {
        continue;
      }
      const overdue = day - task.day;
      items.push({
        id: `task-${task.id}`,
        urgency: overdue > 0 ? 'now' : 'soon',
        title: task.title,
        text: task.detail,
        action: { kind: 'done', taskId: task.id },
        overdueDays: overdue,
      });
    }

    if (light) {
      const wanted = plannedLight(stage, light);
      if (!lightMatches(wanted, light)) {
        items.push({
          id: 'light',
          urgency: 'soon',
          text: t('light_differs', {
            phase: phaseLabel(stage.phase),
            plant: plan.name,
            hours: decimal(stage.lightHours),
            brightness: stage.brightnessPct,
            setHours: decimal(lightHours(light)),
            setBrightness: Math.round(light.brightnessPct),
          }),
          action: { kind: 'fixLight', light: wanted },
        });
      }
    }
  }

  if (status) {
    items.push(...climateAdvice(status));
  }
  return items
    .map((item, order) => ({ item, order }))
    .sort((a, b) => ORDER[a.item.urgency] - ORDER[b.item.urgency] || a.order - b.order)
    .map(({ item }) => item);
}

// Die nächsten offenen Aufgaben ab morgen, für Erinnerungen.
export function upcomingTasks(growing: Growing, now: Date, horizonDays = 60) {
  const day = dayOf(growing.startedAt, now);
  return tasksFor(growing.plan, growing.doseMlPerLitre).filter(
    (task) => task.day > day && task.day <= day + horizonDays && !growing.doneTaskIds.includes(task.id),
  );
}
