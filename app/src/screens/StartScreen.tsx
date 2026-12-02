// Geführter Start: Pflanze wählen, Einkaufsliste, dann jeder Handgriff auf
// einer eigenen Seite. Am Ende startet der Plan und das Licht stellt sich ein.
import { useState } from 'react';
import { Image, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';

import { PrimaryButton, TextButton } from '../components';
import { t } from '../i18n';
import { planImage } from '../plants/images';
import { difficultyLabel, Plan, plans, shoppingList, Task, tasksFor } from '../plants/plans';
import { useTheme } from '../theme';

type Props = {
  doseMlPerLitre: number;
  onStart: (plan: Plan, doneTaskIds: string[]) => void;
  onBack: () => void;
};

export function StartScreen({ doseMlPerLitre, onStart, onBack }: Props) {
  const theme = useTheme();
  const [plan, setPlan] = useState<Plan | null>(null);
  // -1: Einkaufsliste, 0..n-1: Schritte am Starttag
  const [step, setStep] = useState(-1);

  const card = [styles.card, { backgroundColor: theme.surface, borderColor: theme.border }];

  if (!plan) {
    return (
      <ScrollView contentContainerStyle={styles.container}>
        <TextButton theme={theme} label={t('back')} onPress={onBack} />
        <Text style={[styles.title, { color: theme.text }]}>{t('wizard_choose')}</Text>
        <Text style={[styles.note, { color: theme.muted }]}>{t('wizard_choose_hint')}</Text>
        {plans().map((candidate) => (
          <Pressable
            key={candidate.id}
            accessibilityRole="button"
            onPress={() => {
              setPlan(candidate);
              setStep(-1);
            }}
            style={({ pressed }) => [...card, styles.row, { opacity: pressed ? 0.7 : 1 }]}
          >
            <Image source={planImage(candidate.image)} style={styles.thumb} resizeMode="contain" />
            <View style={styles.rowText}>
              <Text style={[styles.name, { color: theme.text }]}>{candidate.name}</Text>
              <Text style={[styles.note, { color: theme.muted }]}>{candidate.tagline}</Text>
              <Text style={[styles.note, { color: theme.accent }]}>
                {difficultyLabel(candidate)} ·{' '}
                {t('wizard_days_to_harvest', { day: candidate.harvest.fromDay })}
              </Text>
            </View>
          </Pressable>
        ))}
      </ScrollView>
    );
  }

  const startTasks: Task[] = tasksFor(plan, doseMlPerLitre).filter((task) => task.day === 0);
  const last = step === startTasks.length - 1;

  return (
    <ScrollView contentContainerStyle={styles.container}>
      <TextButton
        theme={theme}
        label={t('back')}
        onPress={() => (step < 0 ? setPlan(null) : setStep(step - 1))}
      />
      <View style={styles.row}>
        <Image source={planImage(plan.image)} style={styles.thumb} resizeMode="contain" />
        <Text style={[styles.title, styles.rowText, { color: theme.text }]}>{plan.name}</Text>
      </View>

      {step < 0 ? (
        <View style={card}>
          <Text style={[styles.cardTitle, { color: theme.text }]}>{t('wizard_shopping')}</Text>
          {shoppingList(plan).map((item) => (
            <View key={item} style={styles.bullet}>
              <Text style={[styles.body, { color: theme.accent }]}>•</Text>
              <Text style={[styles.body, styles.rowText, { color: theme.text }]}>{item}</Text>
            </View>
          ))}
          <PrimaryButton theme={theme} label={t('wizard_next')} onPress={() => setStep(0)} />
        </View>
      ) : (
        <View style={card}>
          <Text style={[styles.note, { color: theme.muted }]}>
            {t('wizard_step_of', { n: step + 1, total: startTasks.length })}
          </Text>
          <Text style={[styles.cardTitle, { color: theme.text }]}>{startTasks[step].title}</Text>
          <Text style={[styles.body, { color: theme.text }]}>{startTasks[step].detail}</Text>
          {last ? (
            <Text style={[styles.note, { color: theme.muted }]}>{t('wizard_finish_hint')}</Text>
          ) : null}
          <PrimaryButton
            theme={theme}
            label={t(last ? 'wizard_finish' : 'wizard_next')}
            onPress={() =>
              last ? onStart(plan, startTasks.map((task) => task.id)) : setStep(step + 1)
            }
          />
        </View>
      )}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: { padding: 20, gap: 14 },
  title: { fontSize: 26, fontWeight: '700' },
  card: { padding: 18, borderRadius: 20, borderWidth: StyleSheet.hairlineWidth, gap: 14 },
  cardTitle: { fontSize: 19, fontWeight: '700' },
  row: { flexDirection: 'row', alignItems: 'center', gap: 14 },
  rowText: { flex: 1, gap: 2 },
  thumb: { width: 64, height: 64 },
  name: { fontSize: 17, fontWeight: '700' },
  note: { fontSize: 14, lineHeight: 20 },
  body: { fontSize: 16, lineHeight: 23 },
  bullet: { flexDirection: 'row', gap: 8 },
});
