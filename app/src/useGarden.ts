import AsyncStorage from '@react-native-async-storage/async-storage';
import { useCallback, useEffect, useRef, useState } from 'react';

import {
  connectToGarden,
  FoundGarden,
  GardenConnection,
  requestBluetoothPermission,
  scanForGardens,
  watchBluetoothState,
} from './ble';
import { connectToDemoGarden, DEMO_GARDEN_ID } from './demo';
import { t } from './i18n';
import { isTankSize, setTankSize } from './plants/plans';
import {
  CHARACTERISTIC,
  decodeJson,
  decodeSchedule,
  decodeStatus,
  encodeJson,
  encodeSchedule,
  GardenStatus,
  LightSchedule,
  Schedule,
  timeCommand,
} from './protocol';

const LAST_DEVICE_KEY = 'gastrogarden.lastDevice';
const TANK_SIZE_KEY = 'gastrogarden.tankSize';
const SCAN_HINT_AFTER_MS = 15000;

export type Garden = {
  id: string;
  name: string;
  status: GardenStatus | null;
  schedule: Schedule | null;
};

export type GardenState =
  | { phase: 'scanning'; found: FoundGarden[] }
  | { phase: 'connecting'; name: string }
  | { phase: 'connected'; garden: Garden };

// Schreiben scheitert meist, weil das Handy nicht gekoppelt ist: Command,
// Schedule und Settings verlangen eine verschlüsselte Verbindung.
class WriteFailed extends Error {}

function messageOf(error: unknown): string {
  if (error instanceof WriteFailed) {
    return t('pairing_needed');
  }
  return error instanceof Error ? error.message : String(error);
}

async function writeJson(link: GardenConnection, characteristic: string, value: unknown) {
  try {
    await link.write(characteristic, encodeJson(value));
  } catch {
    throw new WriteFailed();
  }
}

// Das Gerät nimmt jeden Write an und meldet das Ergebnis getrennt.
async function sendCommand(link: GardenConnection, command: Record<string, unknown>) {
  await writeJson(link, CHARACTERISTIC.command, command);
  const result = decodeJson(await link.read(CHARACTERISTIC.command));
  if (result.cmd === command.cmd && result.ok === false) {
    throw new Error(String(result.err ?? t('error_rejected', { cmd: String(command.cmd) })));
  }
}

export function useGarden() {
  const [bluetoothOn, setBluetoothOn] = useState(false);
  const [permitted, setPermitted] = useState<boolean | null>(null);
  const [state, setState] = useState<GardenState>({ phase: 'scanning', found: [] });
  const [error, setError] = useState<string | null>(null);
  const [nothingFound, setNothingFound] = useState(false);
  const connection = useRef<GardenConnection | null>(null);
  const lastDeviceId = useRef<string | null>(null);

  const update = useCallback((change: Partial<Garden>) => {
    setState((current) =>
      current.phase === 'connected'
        ? { phase: 'connected', garden: { ...current.garden, ...change } }
        : current,
    );
  }, []);

  useEffect(() => {
    AsyncStorage.getItem(LAST_DEVICE_KEY).then((id) => {
      lastDeviceId.current = id;
    });
    // Gartengröße vom letzten Verbinden, damit Füllmengen auch ohne Verbindung stimmen
    AsyncStorage.getItem(TANK_SIZE_KEY).then((size) => {
      if (isTankSize(size)) {
        setTankSize(size);
      }
    });
  }, []);

  useEffect(() => watchBluetoothState(setBluetoothOn), []);

  useEffect(() => {
    requestBluetoothPermission().then(setPermitted, () => setPermitted(false));
  }, []);

  const scanning = state.phase === 'scanning';
  useEffect(() => {
    if (!scanning || !bluetoothOn || !permitted) {
      return;
    }
    return scanForGardens(
      (garden) =>
        setState((current) =>
          current.phase === 'scanning'
            ? {
                phase: 'scanning',
                found: [...current.found.filter((other) => other.id !== garden.id), garden],
              }
            : current,
        ),
      (scanError) => setError(messageOf(scanError)),
    );
  }, [scanning, bluetoothOn, permitted]);

  const readStatus = useCallback(async () => {
    const link = connection.current;
    if (!link) {
      return null;
    }
    const status = decodeStatus(decodeJson(await link.read(CHARACTERISTIC.status)));
    update({ status });
    return status;
  }, [update]);

  const connect = useCallback(
    async (found: FoundGarden) => {
      setError(null);
      setState({ phase: 'connecting', name: found.name });
      try {
        const link =
          found.id === DEMO_GARDEN_ID ? await connectToDemoGarden() : await connectToGarden(found.id);
        connection.current = link;
        link.onDisconnected(() => {
          connection.current = null;
          setState({ phase: 'scanning', found: [] });
        });

        // Ohne gestellte Uhr bleibt das Licht im Automatikbetrieb aus. Ein
        // ungekoppeltes Handy kann trotzdem lesen; dann kommt der Hinweis.
        try {
          await sendCommand(link, timeCommand());
        } catch (timeError) {
          setError(messageOf(timeError));
        }

        const status = decodeStatus(decodeJson(await link.read(CHARACTERISTIC.status)));
        const schedule = decodeSchedule(decodeJson(await link.read(CHARACTERISTIC.schedule)));
        // Nur die große Version (GN 1/2) meldet eine Pumpe
        const size = status.pump ? 'gn12' : 'gn16';
        setTankSize(size);
        if (found.id !== DEMO_GARDEN_ID) {
          AsyncStorage.setItem(TANK_SIZE_KEY, size);
        }
        setState({ phase: 'connected', garden: { id: found.id, name: found.name, status, schedule } });

        if (found.id !== DEMO_GARDEN_ID) {
          lastDeviceId.current = found.id;
          AsyncStorage.setItem(LAST_DEVICE_KEY, found.id);
        }

        // Notify trägt nur einen Zähler; den Status danach lesen, höchstens
        // einen Lesevorgang gleichzeitig.
        let reading = false;
        link.monitor(CHARACTERISTIC.status, () => {
          if (reading) {
            return;
          }
          reading = true;
          link
            .read(CHARACTERISTIC.status)
            .then((value) => update({ status: decodeStatus(decodeJson(value)) }))
            .catch(() => {})
            .finally(() => {
              reading = false;
            });
        });
      } catch (connectError) {
        const link = connection.current;
        connection.current = null;
        link?.disconnect().catch(() => {});
        setError(messageOf(connectError));
        setState({ phase: 'scanning', found: [] });
      }
    },
    [update],
  );

  const disconnect = useCallback(async () => {
    const link = connection.current;
    connection.current = null;
    lastDeviceId.current = null;
    AsyncStorage.removeItem(LAST_DEVICE_KEY);
    setState({ phase: 'scanning', found: [] });
    await link?.disconnect().catch(() => {});
  }, []);

  // Gibt zurück, ob das Gerät den Zeitplan übernommen hat.
  const saveLight = useCallback(
    async (light: LightSchedule): Promise<boolean> => {
      const link = connection.current;
      if (!link || state.phase !== 'connected') {
        return false;
      }
      setError(null);
      try {
        const schedule = { ...(state.garden.schedule ?? decodeSchedule({})), light };
        await writeJson(link, CHARACTERISTIC.schedule, encodeSchedule(schedule));
        const status = await readStatus();
        if (status?.last?.cmd === 'schedule' && !status.last.ok) {
          throw new Error(status.last.err ?? t('error_schedule_rejected'));
        }
        const stored = decodeSchedule(decodeJson(await link.read(CHARACTERISTIC.schedule)));
        update({ schedule: stored });
        return true;
      } catch (writeError) {
        setError(messageOf(writeError));
        return false;
      }
    },
    [state, readStatus, update],
  );

  const setLightManual = useCallback(
    async (on: boolean | null) => {
      const link = connection.current;
      if (!link) {
        return;
      }
      setError(null);
      try {
        await sendCommand(link, on === null ? { cmd: 'light', mode: 'auto' } : { cmd: 'light', on });
        await readStatus();
      } catch (commandError) {
        setError(messageOf(commandError));
      }
    },
    [readStatus],
  );

  // Den zuletzt verbundenen Garten sofort wieder verbinden, sobald er auftaucht.
  const found = state.phase === 'scanning' ? state.found : null;
  useEffect(() => {
    const known = found?.find((garden) => garden.id === lastDeviceId.current);
    if (known) {
      connect(known);
    }
  }, [found, connect]);

  const searching = scanning && bluetoothOn && permitted === true && found?.length === 0;
  useEffect(() => {
    if (!searching) {
      return;
    }
    const timer = setTimeout(() => setNothingFound(true), SCAN_HINT_AFTER_MS);
    return () => {
      clearTimeout(timer);
      setNothingFound(false);
    };
  }, [searching]);

  return {
    bluetoothOn,
    permitted,
    state,
    error,
    nothingFound,
    connect,
    disconnect,
    saveLight,
    setLightManual,
    clearError: () => setError(null),
  };
}
