import { useState } from 'react';
import { Alert, Image, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';

import { PrimaryButton, Segmented, Stepper, TextButton } from '../components';
import { decimal, locale, t } from '../i18n';
import { AdviceItem, careAdvice, Urgency } from '../plants/advice';
import { progressImage } from '../plants/images';
import {
  assess,
  dayOf,
  Level,
  phaseLabel,
  plannedLight,
  RANGES,
  Range,
  stageAt,
  totalDays,
} from '../plants/plans';
import { GrowingState } from '../plants/useGrowing';
import { clock, LightSchedule, lightHours, MINUTES_PER_DAY, PumpStatus } from '../protocol';
import { Theme, useTheme } from '../theme';
import { Garden } from '../useGarden';

type Props = {
  garden: Garden;
  grow: GrowingState;
  error: string | null;
  onSaveLight: (light: LightSchedule) => Promise<boolean>;
  onStartPlant: () => void;
  onDisconnect: () => void;
};

const START_STEP = 30;
const DURATION_STEP = 30;
const BRIGHTNESS_STEP = 10;

function levelColor(theme: Theme, level: Level | Urgency): string {
  return level === 'green' || level === 'info'
    ? theme.accent
    : level === 'yellow' || level === 'soon'
      ? theme.warning
      : theme.danger;
}

function sameLight(a: LightSchedule, b: LightSchedule): boolean {
  return a.onMinute === b.onMinute && a.offMinute === b.offMinute && a.brightnessPct === b.brightnessPct;
}

export function GardenScreen({ garden, grow, error, onSaveLight, onStartPlant, onDisconnect }: Props) {
  const theme = useTheme();
  const now = new Date();
  const { status, schedule } = garden;
  const { growing, settings } = grow;
  const light = schedule?.light ?? null;

  const [draft, setDraft] = useState<LightSchedule | null>(light);
  const [storedLight, setStoredLight] = useState(light);
  if (storedLight !== light) {
    setStoredLight(light);
    setDraft(light);
  }
  const [saving, setSaving] = useState(false);

  const advice = careAdvice({ growing, status, light, now });
  const day = growing ? dayOf(growing.startedAt, now) : 0;
  const stageInfo = growing ? stageAt(growing.plan, day) : null;

  const tile = (label: string, value: number | null, unit: string, range: Range, digits = 1) => (
    <Tile
      theme={theme}
      label={label}
      value={value === null ? '–' : `${decimal(value, digits)} ${unit}`}
      level={value === null ? undefined : assess(value, range)}
    />
  );

  const save = async (next: LightSchedule) => {
    setSaving(true);
    await onSaveLight(next);
    setSaving(false);
  };

  const confirmStop = () =>
    Alert.alert(t('plant_stop_title'), t('plant_stop_message'), [
      { text: t('cancel'), style: 'cancel' },
      { text: t('plant_stop'), style: 'destructive', onPress: grow.stop },
      { text: t('plant_restart'), onPress: onStartPlant },
    ]);

  const card = [styles.card, { backgroundColor: theme.surface, borderColor: theme.border }];
  const sensors = status?.sensors;

  return (
    <ScrollView contentContainerStyle={styles.container}>
      <View style={styles.header}>
        <View style={styles.headerText}>
          <Text style={[styles.title, { color: theme.text }]}>{garden.name}</Text>
          {status ? (
            <Text style={[styles.subtitle, { color: theme.muted }]}>
              {t('firmware_line', { fw: status.firmware })}
              {status.pump ? ` · ${t('garden_size_gn12')}` : ''}
            </Text>
          ) : null}
        </View>
        <TextButton theme={theme} label={t('disconnect')} onPress={onDisconnect} />
      </View>

      {error ? <Text style={[styles.error, { color: theme.danger }]}>{error}</Text> : null}

      <View style={styles.tiles}>
        {tile(t('tile_air'), sensors?.airTempC ?? null, '°C', RANGES.airTempC)}
        {tile(t('tile_humidity'), sensors?.humidityPct ?? null, '%', RANGES.humidityPct, 0)}
      </View>
      <View style={styles.tiles}>
        {tile(t('tile_water_temp'), sensors?.waterTempC ?? null, '°C', RANGES.waterTempC)}
        <Tile
          theme={theme}
          label={t('tile_water')}
          value={sensors?.waterOk == null ? '–' : t(sensors.waterOk ? 'water_ok' : 'water_empty')}
          level={sensors?.waterOk == null ? undefined : sensors.waterOk ? 'green' : 'red'}
        />
      </View>
      {status?.pump ? (
        <View style={styles.tiles}>
          <Tile
            theme={theme}
            label={t('tile_pump')}
            value={pumpText(status.pump)}
            level={status.pump.blocked === 'water_low' ? 'red' : 'green'}
          />
        </View>
      ) : null}

      <View style={card}>
        <Text style={[styles.cardTitle, { color: theme.text }]}>{t('todo_title')}</Text>
        {!growing ? (
          <Text style={[styles.note, { color: theme.muted }]}>{t('todo_no_plant')}</Text>
        ) : advice.length === 0 ? (
          <Text style={[styles.adviceText, { color: theme.text }]}>{t('todo_nothing')}</Text>
        ) : null}
        {advice.map((item) => (
          <AdviceRow
            key={item.id}
            theme={theme}
            item={item}
            onDone={grow.markDone}
            onFixLight={(next) => save(next)}
          />
        ))}
      </View>

      <View style={card}>
        <Text style={[styles.cardTitle, { color: theme.text }]}>{t('plant_title')}</Text>
        {growing && stageInfo ? (
          <>
            <View style={styles.plant}>
              <Image
                source={progressImage(day, growing.plan.harvest.fromDay)}
                style={styles.plantImage}
                resizeMode="contain"
                accessibilityIgnoresInvertColors
              />
              <View style={styles.plantText}>
                <Text style={[styles.plantName, { color: theme.text }]}>{growing.plan.name}</Text>
                <Text style={[styles.note, { color: theme.text }]}>
                  {t('plant_day', { day, phase: phaseLabel(stageInfo.stage.phase) })}
                </Text>
                <Text style={[styles.note, { color: theme.muted }]}>
                  {t('plant_started', { date: growing.startedAt.toLocaleDateString(locale()) })}
                </Text>
                {stageInfo.index + 1 < growing.plan.stages.length ? (
                  <Text style={[styles.note, { color: theme.muted }]}>
                    {t('plant_next_phase', {
                      day: stageInfo.endDay,
                      phase: phaseLabel(growing.plan.stages[stageInfo.index + 1].phase),
                    })}
                  </Text>
                ) : null}
                {day < growing.plan.harvest.fromDay ? (
                  <Text style={[styles.note, { color: theme.muted }]}>
                    {t('plant_harvest_from', { day: growing.plan.harvest.fromDay })}
                  </Text>
                ) : null}
              </View>
            </View>
            <ProgressBar theme={theme} value={day / totalDays(growing.plan)} />
            {day >= growing.plan.harvest.fromDay ? (
              <>
                <Text style={[styles.label, { color: theme.text }]}>{t('plant_how_harvest')}</Text>
                <Text style={[styles.note, { color: theme.text }]}>{growing.plan.harvest.how}</Text>
              </>
            ) : null}
            <View style={styles.actions}>
              <TextButton theme={theme} label={t('plant_restart')} onPress={onStartPlant} />
              <TextButton theme={theme} label={t('plant_stop')} danger onPress={confirmStop} />
            </View>
          </>
        ) : (
          <PrimaryButton theme={theme} label={t('plant_start')} onPress={onStartPlant} />
        )}
      </View>

      {light && draft ? (
        <View style={card}>
          <View style={styles.cardHeader}>
            <Text style={[styles.cardTitle, { color: theme.text }]}>{t('light_title')}</Text>
            <Text style={[styles.badge, { color: theme.accent, backgroundColor: theme.accentSoft }]}>
              {t(status?.light.on ? 'light_on' : 'light_off')}
            </Text>
          </View>
          {growing ? (
            <Segmented
              theme={theme}
              options={[
                { value: 'auto', label: 'Nach Plan' },
                { value: 'manual', label: 'Selbst' },
              ]}
              selected={settings.autoLight ? 'auto' : 'manual'}
              onSelect={(value) => grow.updateSettings({ autoLight: value === 'auto' })}
            />
          ) : null}
          <Text style={[styles.note, { color: theme.muted }]}>
            {t(growing && settings.autoLight ? 'light_auto_hint' : 'light_manual_hint')}
          </Text>
          <Stepper
            theme={theme}
            label={t('sunrise')}
            value={clock(draft.onMinute)}
            onDecrease={() => setDraft(shiftOn(draft, -START_STEP))}
            onIncrease={() => setDraft(shiftOn(draft, START_STEP))}
          />
          {growing && settings.autoLight ? null : (
            <>
              <Stepper
                theme={theme}
                label={t('duration')}
                value={`${decimal(lightHours(draft))} h`}
                onDecrease={() => setDraft(shiftDuration(draft, -DURATION_STEP))}
                onIncrease={() => setDraft(shiftDuration(draft, DURATION_STEP))}
              />
              <Stepper
                theme={theme}
                label={t('brightness')}
                value={`${Math.round(draft.brightnessPct)} %`}
                onDecrease={() => setDraft(shiftBrightness(draft, -BRIGHTNESS_STEP))}
                onIncrease={() => setDraft(shiftBrightness(draft, BRIGHTNESS_STEP))}
              />
            </>
          )}
          <Text style={[styles.note, { color: theme.muted }]}>
            {t('sunset', { time: clock(draft.offMinute) })}
            {growing && settings.autoLight && stageInfo
              ? ` ${t('light_planned', {
                  hours: decimal(stageInfo.stage.lightHours),
                  brightness: stageInfo.stage.brightnessPct,
                  phase: phaseLabel(stageInfo.stage.phase),
                })}`
              : ''}
          </Text>
          <PrimaryButton
            theme={theme}
            label={t(saving ? 'saving' : 'save')}
            disabled={sameLight(draft, light) || saving}
            onPress={() =>
              save(growing && settings.autoLight && stageInfo ? plannedLight(stageInfo.stage, draft) : draft)
            }
          />
        </View>
      ) : null}

      <View style={card}>
        <Text style={[styles.cardTitle, { color: theme.text }]}>{t('fertiliser_title')}</Text>
        <Stepper
          theme={theme}
          label={t('fertiliser_dose')}
          value={t('unit_ml_per_litre', { value: decimal(settings.doseMlPerLitre) })}
          onDecrease={() =>
            grow.updateSettings({ doseMlPerLitre: Math.max(0.5, settings.doseMlPerLitre - 0.5) })
          }
          onIncrease={() =>
            grow.updateSettings({ doseMlPerLitre: Math.min(10, settings.doseMlPerLitre + 0.5) })
          }
        />
        <Text style={[styles.note, { color: theme.muted }]}>{t('fertiliser_dose_hint')}</Text>
      </View>
    </ScrollView>
  );
}

function shiftOn(light: LightSchedule, delta: number): LightSchedule {
  const hours = (light.offMinute - light.onMinute + MINUTES_PER_DAY) % MINUTES_PER_DAY;
  const on = (light.onMinute + delta + MINUTES_PER_DAY) % MINUTES_PER_DAY;
  return { ...light, onMinute: on, offMinute: (on + hours) % MINUTES_PER_DAY };
}

function shiftDuration(light: LightSchedule, delta: number): LightSchedule {
  const current = (light.offMinute - light.onMinute + MINUTES_PER_DAY) % MINUTES_PER_DAY;
  const next = Math.min(20 * 60, Math.max(4 * 60, current + delta));
  return { ...light, offMinute: (light.onMinute + next) % MINUTES_PER_DAY };
}

function shiftBrightness(light: LightSchedule, delta: number): LightSchedule {
  return { ...light, brightnessPct: Math.min(100, Math.max(10, light.brightnessPct + delta)) };
}

function Tile(props: { theme: Theme; label: string; value: string; level?: Level }) {
  const { theme, level } = props;
  return (
    <View style={[styles.tile, { backgroundColor: theme.surface, borderColor: theme.border }]}>
      <Text style={[styles.tileValue, { color: theme.text }]}>{props.value}</Text>
      <Text style={[styles.tileLabel, { color: theme.muted }]}>{props.label}</Text>
      {level ? (
        <View style={styles.level}>
          <View style={[styles.dot, { backgroundColor: levelColor(theme, level) }]} />
          <Text style={[styles.tileLabel, { color: levelColor(theme, level) }]}>{t(`level_${level}`)}</Text>
        </View>
      ) : null}
    </View>
  );
}

function ProgressBar({ theme, value }: { theme: Theme; value: number }) {
  return (
    <View style={[styles.progress, { backgroundColor: theme.accentSoft }]}>
      <View
        style={[
          styles.progressFill,
          { backgroundColor: theme.accent, width: `${Math.round(Math.min(1, Math.max(0.02, value)) * 100)}%` },
        ]}
      />
    </View>
  );
}

function AdviceRow(props: {
  theme: Theme;
  item: AdviceItem;
  onDone: (taskId: string) => void;
  onFixLight: (light: LightSchedule) => void;
}) {
  const { theme, item } = props;
  const color = levelColor(theme, item.urgency);
  return (
    <View style={styles.advice}>
      <View style={[styles.dot, styles.adviceDot, { backgroundColor: color }]} />
      <View style={styles.adviceBody}>
        {item.title ? (
          <Text style={[styles.adviceTitle, { color: theme.text }]}>
            {item.title}
            {item.overdueDays ? (
              <Text style={{ color: theme.danger }}> · {t('todo_overdue', { days: item.overdueDays })}</Text>
            ) : null}
          </Text>
        ) : null}
        <Text style={[styles.adviceText, { color: theme.text }]}>{item.text}</Text>
        {item.action ? (
          <Pressable
            accessibilityRole="button"
            onPress={() =>
              item.action!.kind === 'done'
                ? props.onDone(item.action!.taskId)
                : props.onFixLight(item.action!.light)
            }
            style={({ pressed }) => [
              styles.adviceButton,
              { backgroundColor: theme.accentSoft, opacity: pressed ? 0.6 : 1 },
            ]}
          >
            <Text style={[styles.adviceButtonText, { color: theme.accent }]}>
              {item.action.kind === 'done' ? `✓ ${t('todo_done')}` : t('todo_fix_light')}
            </Text>
          </Pressable>
        ) : null}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { padding: 20, gap: 12 },
  header: { flexDirection: 'row', alignItems: 'center', marginTop: 8, marginBottom: 4 },
  headerText: { flex: 1 },
  title: { fontSize: 26, fontWeight: '700' },
  subtitle: { fontSize: 14, marginTop: 2 },
  error: { fontSize: 15, lineHeight: 20 },
  tiles: { flexDirection: 'row', gap: 12 },
  tile: {
    flex: 1,
    paddingVertical: 14,
    paddingHorizontal: 12,
    borderRadius: 16,
    borderWidth: StyleSheet.hairlineWidth,
    gap: 2,
  },
  tileValue: { fontSize: 22, fontWeight: '700', fontVariant: ['tabular-nums'] },
  tileLabel: { fontSize: 13 },
  level: { flexDirection: 'row', alignItems: 'center', gap: 6, marginTop: 2 },
  dot: { width: 8, height: 8, borderRadius: 4 },
  card: { padding: 18, borderRadius: 20, borderWidth: StyleSheet.hairlineWidth, gap: 14, marginTop: 4 },
  cardHeader: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  cardTitle: { fontSize: 19, fontWeight: '700' },
  badge: {
    fontSize: 13,
    fontWeight: '700',
    paddingHorizontal: 10,
    paddingVertical: 4,
    borderRadius: 999,
    overflow: 'hidden',
  },
  note: { fontSize: 14, lineHeight: 20 },
  label: { fontSize: 15, fontWeight: '600' },
  plant: { flexDirection: 'row', alignItems: 'center', gap: 14 },
  plantImage: { width: 84, height: 84 },
  plantText: { flex: 1, gap: 2 },
  plantName: { fontSize: 17, fontWeight: '700' },
  progress: { height: 8, borderRadius: 4, overflow: 'hidden' },
  progressFill: { height: 8, borderRadius: 4 },
  actions: { flexDirection: 'row', gap: 24 },
  advice: { flexDirection: 'row', gap: 10 },
  adviceDot: { marginTop: 7 },
  adviceBody: { flex: 1, gap: 4 },
  adviceTitle: { fontSize: 16, fontWeight: '700' },
  adviceText: { fontSize: 16, lineHeight: 22 },
  adviceButton: {
    alignSelf: 'flex-start',
    paddingHorizontal: 14,
    paddingVertical: 8,
    borderRadius: 999,
    marginTop: 4,
  },
  adviceButtonText: { fontSize: 15, fontWeight: '700' },
});

function pumpText(pump: PumpStatus): string {
  if (pump.on) {
    return t('pump_running');
  }
  if (pump.blocked) {
    return t(pump.blocked === 'water_low' ? 'pump_water_low' : pump.blocked === 'night' ? 'pump_night' : 'pump_off');
  }
  return pump.nextS == null ? '–' : t('pump_next', { min: Math.max(1, Math.round(pump.nextS / 60)) });
}
