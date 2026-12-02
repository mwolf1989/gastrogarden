// Texte der App. Vorerst nur Deutsch; t() hält die Stellen fest, an denen
// später eine zweite Sprache einhängt.

const de = {
  decrease: 'verringern',
  increase: 'erhöhen',
  cancel: 'Abbrechen',
  back: 'Zurück',
  save: 'Speichern',
  saving: 'Speichere …',

  // Suche
  app_name: 'Gastrogarden',
  scan_no_permission:
    'Ohne Bluetooth-Berechtigung findet die App deinen Garten nicht. Erlaube sie in den Einstellungen.',
  scan_bluetooth_off: 'Bluetooth ist ausgeschaltet. Schalte es ein, um deinen Garten zu finden.',
  scan_connecting: 'Verbinde mit {name} …',
  scan_nothing_found:
    'Noch kein Garten gefunden. Ist er eingesteckt und höchstens ein paar Meter entfernt?',
  scan_searching: 'Suche nach deinem Garten …',
  scan_tap_to_connect: 'Tippe auf deinen Garten, um ihn zu verbinden.',
  connect: 'Verbinden',
  demo_show: 'Demo-Garten ansehen',
  demo_name: 'Demo-Garten',
  pairing_needed:
    'Dein Handy ist noch nicht mit dem Garten gekoppelt. Halte die Taste am Garten 3 Sekunden gedrückt, bis das Licht schnell blinkt, und versuche es dann noch einmal.',

  // Garten
  disconnect: 'Trennen',
  tile_air: 'Luft',
  tile_humidity: 'Luftfeuchte',
  tile_water_temp: 'Wasser',
  tile_water: 'Wasserstand',
  water_ok: 'OK',
  water_empty: 'Leer',
  level_green: 'gut',
  level_yellow: 'geht so',
  level_red: 'kritisch',
  firmware_line: 'Firmware {fw}',
  todo_title: 'Was ist zu tun?',
  todo_nothing: 'Heute ist nichts zu tun. Schau morgen wieder vorbei.',
  todo_no_plant: 'Noch nichts gepflanzt. Tippe unten auf „Pflanze starten“, die App führt dich durch alles.',
  todo_done: 'Erledigt',
  todo_overdue: 'seit {days} Tagen fällig',
  todo_today: 'heute',
  todo_fix_light: 'Licht anpassen',
  plant_title: 'Deine Pflanze',
  plant_start: 'Pflanze starten',
  plant_day: 'Tag {day} · {phase}',
  plant_started: 'Gestartet am {date}',
  plant_next_phase: 'Ab Tag {day}: {phase}',
  plant_harvest_from: 'Ernte ab Tag {day}',
  plant_how_harvest: 'So erntest du',
  plant_stop: 'Beenden',
  plant_stop_title: 'Pflanze beenden?',
  plant_stop_message:
    'Die App vergisst den Plan und die erledigten Aufgaben. Das Licht läuft mit dem letzten Zeitplan weiter.',
  plant_restart: 'Neu starten',
  light_title: 'Licht',
  light_on: 'An',
  light_off: 'Aus',
  light_auto: 'Automatisch nach Plan',
  light_auto_hint: 'Die App stellt Dauer und Helligkeit passend zur Phase ein.',
  light_manual_hint: 'Du stellst das Licht selbst ein.',
  sunrise: 'Licht an um',
  duration: 'Dauer',
  brightness: 'Helligkeit',
  sunset: 'Licht aus um {time} Uhr.',
  light_planned: '{hours} h Licht bei {brightness} % Helligkeit, wie es der Plan in der Phase {phase} vorsieht.',
  fertiliser_title: 'Dein Dünger',
  fertiliser_dose: 'Dosis laut Flasche',
  fertiliser_dose_hint:
    'Steht auf der Flasche, meist in ml pro Liter. Die App rechnet daraus die Mengen für deinen Behälter aus.',
  unit_ml_per_litre: '{value} ml/l',

  // Start-Assistent
  wizard_choose: 'Was möchtest du ziehen?',
  wizard_choose_hint: 'Neu dabei? Fang mit Kresse an. Sie ist in einer Woche fertig und zeigt, dass alles läuft.',
  wizard_difficulty_1: 'leicht',
  wizard_difficulty_2: 'braucht Geduld',
  wizard_days_to_harvest: 'Ernte ab Tag {day}',
  wizard_shopping: 'Das brauchst du',
  wizard_steps: 'So geht’s',
  wizard_step_of: 'Schritt {n} von {total}',
  wizard_next: 'Weiter',
  wizard_finish: 'Fertig, Garten starten',
  wizard_finish_hint:
    'Die App stellt jetzt das Licht ein und sagt dir an jedem Tag, was zu tun ist.',
  shop_seeds: 'Samen: {name}',
  shop_medium: '{medium}',
  shop_baskets: '2 Pflanzkörbe: gedruckt (net_pot aus 3d-druck/) oder gekaufte 2"-Netztöpfe',
  shop_fertiliser: 'Flüssiger Hydro-Dünger (Einkomponenten, für Kräuter und Salat)',
  shop_syringe: 'Eine 5-ml-Spritze ohne Nadel zum Abmessen (Apotheke)',
  shop_jug: 'Ein Messbecher',

  // Ratschläge
  refill_now:
    'Wasser ist leer: Mische {water} Leitungswasser mit {fert} Dünger und gieße es nach, {fillHint}.',
  refill_now_plain: 'Wasser ist leer: Gieße {water} Leitungswasser nach, {fillHint}.',
  light_differs: 'In der Phase {phase} braucht {plant} {hours} h Licht bei {brightness} %. Eingestellt sind {setHours} h bei {setBrightness} %.',
  air_too_cold: 'Es ist zu kalt ({value}). Unter 18 °C wächst kaum etwas. Stell den Garten an einen wärmeren Platz.',
  air_too_warm: 'Es ist zu warm ({value}). Stell den Garten nicht ans Fenster oder an die Heizung.',
  humidity_low: 'Die Luft ist sehr trocken ({value}). Kein Problem für Kräuter, Keimlinge mögen es feuchter.',
  humidity_high: 'Die Luft ist sehr feucht ({value}). Lüfte öfter, sonst droht Schimmel.',
  water_too_warm:
    'Das Wasser ist zu warm ({value}). Über 24 °C faulen die Wurzeln leichter. Garten weg von Wärmequellen stellen.',
  time_not_set: 'Die Uhr des Gartens ist nicht gestellt. Verbinde dich noch einmal, die App stellt sie.',
  sensor_error: 'Ein Sensor antwortet nicht. Prüfe, ob alle Stecker fest sitzen.',

  phase_keimung: 'Keimung',
  phase_wachstum: 'Wachstum',
  phase_ernte: 'Ernte',

  litres: '{value} l',
  ml: '{value} ml',
  days_one: '{count} Tag',
  days_other: '{count} Tage',

  reminder_title: 'Dein Garten: {task}',
  reminder_body: 'Öffne die App, dort steht, was zu tun ist.',
};

export type Key = keyof typeof de;

export function t(key: Key, values: Record<string, string | number> = {}): string {
  return de[key].replace(/\{(\w+)\}/g, (_, name: string) => String(values[name]));
}

export function locale(): string {
  return 'de-DE';
}

// Dezimalkomma, höchstens die angegebene Zahl Nachkommastellen.
export function decimal(value: number, maxDigits = 1): string {
  const factor = 10 ** maxDigits;
  return String(Math.round(value * factor) / factor).replace('.', ',');
}

export const litres = (value: number) => t('litres', { value: decimal(value, 2) });
export const ml = (value: number) => t('ml', { value: decimal(value, 1) });
export const days = (count: number) => t(count === 1 ? 'days_one' : 'days_other', { count });
