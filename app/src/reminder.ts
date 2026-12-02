// Erinnerungen an die Aufgaben des Plans als lokale Mitteilungen auf dem
// Handy. Die App weiß nur bei bestehender Verbindung, wie es dem Garten geht,
// deshalb erinnert sie an Termine, nicht an Messwerte.
import * as Notifications from 'expo-notifications';

import { t } from './i18n';
import { Growing, upcomingTasks } from './plants/advice';

const REMINDER_HOUR = 18;

export async function scheduleTaskReminders(growing: Growing | null): Promise<void> {
  await Notifications.cancelAllScheduledNotificationsAsync();
  if (!growing) {
    return;
  }
  let permission = await Notifications.getPermissionsAsync();
  if (!permission.granted && permission.canAskAgain) {
    permission = await Notifications.requestPermissionsAsync();
  }
  if (!permission.granted) {
    return;
  }
  const byDay = new Map<number, string[]>();
  for (const task of upcomingTasks(growing, new Date())) {
    byDay.set(task.day, [...(byDay.get(task.day) ?? []), task.title]);
  }
  for (const [day, titles] of byDay) {
    const date = new Date(growing.startedAt);
    date.setDate(date.getDate() + day);
    date.setHours(REMINDER_HOUR, 0, 0, 0);
    if (date.getTime() <= Date.now()) {
      continue;
    }
    await Notifications.scheduleNotificationAsync({
      content: {
        title: t('reminder_title', { task: titles.join(', ') }),
        body: t('reminder_body'),
      },
      trigger: { type: Notifications.SchedulableTriggerInputTypes.DATE, date },
    });
  }
}
