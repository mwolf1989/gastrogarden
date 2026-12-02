import { StatusBar } from 'expo-status-bar';
import { useEffect, useRef, useState } from 'react';
import { SafeAreaProvider, SafeAreaView } from 'react-native-safe-area-context';

import { dayOf, lightMatches, plannedLight, stageAt } from './src/plants/plans';
import { useGrowing } from './src/plants/useGrowing';
import { scheduleTaskReminders } from './src/reminder';
import { GardenScreen } from './src/screens/GardenScreen';
import { ScanScreen } from './src/screens/ScanScreen';
import { StartScreen } from './src/screens/StartScreen';
import { useTheme } from './src/theme';
import { useGarden } from './src/useGarden';

export default function App() {
  const theme = useTheme();
  const { bluetoothOn, permitted, state, error, nothingFound, connect, disconnect, saveLight } =
    useGarden();
  const garden = state.phase === 'connected' ? state.garden : null;
  const grow = useGrowing(garden?.id ?? null);
  const [starting, setStarting] = useState(false);

  // Licht automatisch nach Plan: weicht der Zeitplan im Gerät von der Phase
  // ab, stellt die App ihn um. Je Phase und Verbindung nur ein Versuch, damit
  // ein abgelehnter Write (nicht gekoppelt) keine Schleife auslöst.
  const tried = useRef<string | null>(null);
  const light = garden?.schedule?.light ?? null;
  const { growing, settings } = grow;
  useEffect(() => {
    if (!garden || !light || !growing || !settings.autoLight) {
      return;
    }
    const { stage, index } = stageAt(growing.plan, dayOf(growing.startedAt, new Date()));
    const wanted = plannedLight(stage, light);
    const key = `${garden.id}:${growing.plan.id}:${growing.startedAt.getTime()}:${index}`;
    if (lightMatches(wanted, light) || tried.current === key) {
      return;
    }
    tried.current = key;
    saveLight(wanted);
  }, [garden, light, growing, settings.autoLight, saveLight]);

  useEffect(() => {
    if (!garden) {
      tried.current = null;
    }
  }, [garden]);

  // Erinnerungen neu planen, wenn sich Plan oder erledigte Aufgaben ändern.
  const reminderKey = growing
    ? `${growing.plan.id}:${growing.startedAt.getTime()}:${growing.doneTaskIds.join(',')}`
    : 'none';
  useEffect(() => {
    if (!grow.loaded || garden?.id === 'demo') {
      return;
    }
    scheduleTaskReminders(growing).catch((reminderError) =>
      console.warn('Erinnerungen konnten nicht geplant werden', reminderError),
    );
    // growing ändert sich bei jedem Rendern; reminderKey fasst es zusammen.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [reminderKey, grow.loaded, garden?.id]);

  let screen;
  if (garden && starting) {
    screen = (
      <StartScreen
        doseMlPerLitre={settings.doseMlPerLitre}
        onStart={(plan, doneTaskIds) => {
          grow.start(plan.id, doneTaskIds);
          setStarting(false);
        }}
        onBack={() => setStarting(false)}
      />
    );
  } else if (garden) {
    screen = (
      <GardenScreen
        garden={garden}
        grow={grow}
        error={error}
        onSaveLight={saveLight}
        onStartPlant={() => setStarting(true)}
        onDisconnect={() => {
          setStarting(false);
          disconnect();
        }}
      />
    );
  } else {
    screen = (
      <ScanScreen
        bluetoothOn={bluetoothOn}
        permitted={permitted}
        found={state.phase === 'scanning' ? state.found : []}
        connectingTo={state.phase === 'connecting' ? state.name : null}
        nothingFound={nothingFound}
        error={error}
        onConnect={connect}
      />
    );
  }

  return (
    <SafeAreaProvider>
      <SafeAreaView style={{ flex: 1, backgroundColor: theme.background }}>
        <StatusBar style="auto" />
        {screen}
      </SafeAreaView>
    </SafeAreaProvider>
  );
}
