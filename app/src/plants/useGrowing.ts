// Was im Garten wächst, gespeichert auf dem Handy (das Gerät kennt keine
// Pflanzen). Ein Eintrag je Garten, dazu Einstellungen für alle Gärten.
import AsyncStorage from '@react-native-async-storage/async-storage';
import { useCallback, useEffect, useState } from 'react';

import { DEMO_GARDEN_ID } from '../demo';
import { Growing } from './advice';
import { DEFAULT_DOSE_ML_PER_LITRE, planById } from './plans';

type Stored = { planId: string; startedAt: string; doneTaskIds: string[] };
type Settings = { doseMlPerLitre: number; autoLight: boolean };

const SETTINGS_KEY = 'gastrogarden.settings';
const growKey = (gardenId: string) => `gastrogarden.grow.${gardenId}`;

const DEFAULT_SETTINGS: Settings = { doseMlPerLitre: DEFAULT_DOSE_ML_PER_LITRE, autoLight: true };

// Der Demo-Garten zeigt gleich einen laufenden Basilikum, an dem Tag, an
// dem das Vereinzeln ansteht.
function demoStored(): Stored {
  const startedAt = new Date();
  startedAt.setDate(startedAt.getDate() - 17);
  return {
    planId: 'basilikum',
    startedAt: startedAt.toISOString(),
    doneTaskIds: ['start-0', 'start-1', 'start-2', 'start-3', 'germinated', 'check-2', 'phase-1'],
  };
}

export function useGrowing(gardenId: string | null) {
  // Gespeicherter Stand samt Garten, zu dem er gehört; so zeigt ein
  // Gartenwechsel nie kurz den Plan des vorigen Gartens.
  const [entry, setEntry] = useState<{ gardenId: string; stored: Stored | null } | null>(null);
  const [settings, setSettings] = useState<Settings>(DEFAULT_SETTINGS);

  useEffect(() => {
    AsyncStorage.getItem(SETTINGS_KEY).then((text) => {
      if (text) {
        setSettings({ ...DEFAULT_SETTINGS, ...JSON.parse(text) });
      }
    });
  }, []);

  useEffect(() => {
    if (!gardenId) {
      return;
    }
    AsyncStorage.getItem(growKey(gardenId)).then((text) => {
      const stored = text
        ? (JSON.parse(text) as Stored)
        : gardenId === DEMO_GARDEN_ID
          ? demoStored()
          : null;
      setEntry({ gardenId, stored });
    });
  }, [gardenId]);

  const loaded = gardenId !== null && entry?.gardenId === gardenId;
  const stored = loaded ? entry.stored : null;
  const persist = useCallback(
    (next: Stored | null) => {
      if (!gardenId) {
        return;
      }
      setEntry({ gardenId, stored: next });
      if (next) {
        AsyncStorage.setItem(growKey(gardenId), JSON.stringify(next));
      } else {
        AsyncStorage.removeItem(growKey(gardenId));
      }
    },
    [gardenId],
  );

  const updateSettings = useCallback((change: Partial<Settings>) => {
    setSettings((current) => {
      const next = { ...current, ...change };
      AsyncStorage.setItem(SETTINGS_KEY, JSON.stringify(next));
      return next;
    });
  }, []);

  const plan = stored ? planById(stored.planId) : undefined;
  const growing: Growing | null =
    stored && plan
      ? {
          plan,
          startedAt: new Date(stored.startedAt),
          doneTaskIds: stored.doneTaskIds,
          doseMlPerLitre: settings.doseMlPerLitre,
        }
      : null;

  return {
    loaded,
    growing,
    settings,
    updateSettings,
    start: (planId: string, doneTaskIds: string[] = []) =>
      persist({ planId, startedAt: new Date().toISOString(), doneTaskIds }),
    stop: () => persist(null),
    markDone: (taskId: string) =>
      stored && persist({ ...stored, doneTaskIds: [...new Set([...stored.doneTaskIds, taskId])] }),
  };
}

export type GrowingState = ReturnType<typeof useGrowing>;
