// Texte der App auf Deutsch und Englisch. Die Sprache folgt der Einstellung
// des Handys: Deutsch, wenn das Handy auf Deutsch steht, sonst Englisch.

export type Language = 'de' | 'en';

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
  tile_pump: 'Pumpe',
  pump_running: 'läuft',
  pump_next: 'in {min} min',
  pump_night: 'Nachtruhe',
  pump_water_low: 'aus, Wasser leer',
  pump_off: 'aus',
  garden_size_gn12: 'Große Version GN 1/2 mit Pumpe',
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
  shop_baskets: '{pots} Pflanzkörbe: gedruckt (net_pot aus 3d-druck/) oder gekaufte 2"-Netztöpfe',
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

  fert_none: 'keinen',
  sowing_text: '{medium}. Pro Topf {seeds}, {depth}.',
  harvest_first: 'Erste Ernte',
  error_rejected: 'Der Garten hat „{cmd}“ abgelehnt.',
  error_schedule_rejected: 'Der Garten hat den Zeitplan abgelehnt.',
  error_no_json: 'Der Garten hat eine unlesbare Antwort geschickt.',
};

export type Key = keyof typeof de;

const en: Record<Key, string> = {
  decrease: 'decrease',
  increase: 'increase',
  cancel: 'Cancel',
  back: 'Back',
  save: 'Save',
  saving: 'Saving …',

  // Suche
  app_name: 'Gastrogarden',
  scan_no_permission:
    'Without Bluetooth permission the app can’t find your garden. Please allow it in Settings.',
  scan_bluetooth_off: 'Bluetooth is off. Turn it on to find your garden.',
  scan_connecting: 'Connecting to {name} …',
  scan_nothing_found:
    'No garden found yet. Is it plugged in and no more than a few metres away?',
  scan_searching: 'Looking for your garden …',
  scan_tap_to_connect: 'Tap your garden to connect.',
  connect: 'Connect',
  demo_show: 'Try the demo garden',
  demo_name: 'Demo garden',
  pairing_needed:
    'Your phone isn’t paired with the garden yet. Hold the button on the garden for 3 seconds until the light blinks fast, then try again.',

  // Garten
  disconnect: 'Disconnect',
  tile_air: 'Air',
  tile_humidity: 'Humidity',
  tile_water_temp: 'Water',
  tile_water: 'Water level',
  water_ok: 'OK',
  water_empty: 'Empty',
  tile_pump: 'Pump',
  pump_running: 'running',
  pump_next: 'in {min} min',
  pump_night: 'quiet at night',
  pump_water_low: 'off, water empty',
  pump_off: 'off',
  garden_size_gn12: 'Large version GN 1/2 with pump',
  level_green: 'good',
  level_yellow: 'okay',
  level_red: 'critical',
  firmware_line: 'Firmware {fw}',
  todo_title: 'What to do',
  todo_nothing: 'Nothing to do today. Check back tomorrow.',
  todo_no_plant: 'Nothing planted yet. Tap “Start a plant” below and the app will guide you through everything.',
  todo_done: 'Done',
  todo_overdue: 'due {days} days ago',
  todo_today: 'today',
  todo_fix_light: 'Adjust light',
  plant_title: 'Your plant',
  plant_start: 'Start a plant',
  plant_day: 'Day {day} · {phase}',
  plant_started: 'Started on {date}',
  plant_next_phase: 'From day {day}: {phase}',
  plant_harvest_from: 'Harvest from day {day}',
  plant_how_harvest: 'How to harvest',
  plant_stop: 'Stop',
  plant_stop_title: 'Stop this plant?',
  plant_stop_message:
    'The app forgets the plan and the completed tasks. The light keeps running on the last schedule.',
  plant_restart: 'Start over',
  light_title: 'Light',
  light_on: 'On',
  light_off: 'Off',
  light_auto: 'Automatic by plan',
  light_auto_hint: 'The app sets duration and brightness to suit the phase.',
  light_manual_hint: 'You set the light yourself.',
  sunrise: 'Light on at',
  duration: 'Duration',
  brightness: 'Brightness',
  sunset: 'Light off at {time}.',
  light_planned: '{hours} h of light at {brightness} % brightness, as the plan intends for the {phase} phase.',
  fertiliser_title: 'Your fertiliser',
  fertiliser_dose: 'Dose from the bottle',
  fertiliser_dose_hint:
    'It’s on the bottle, usually in ml per litre. The app works out the amounts for your container.',
  unit_ml_per_litre: '{value} ml/l',

  // Start-Assistent
  wizard_choose: 'What would you like to grow?',
  wizard_choose_hint: 'New to this? Start with cress. It’s ready in a week and shows that everything works.',
  wizard_difficulty_1: 'easy',
  wizard_difficulty_2: 'needs patience',
  wizard_days_to_harvest: 'Harvest from day {day}',
  wizard_shopping: 'What you need',
  wizard_steps: 'How it works',
  wizard_step_of: 'Step {n} of {total}',
  wizard_next: 'Next',
  wizard_finish: 'Done, start the garden',
  wizard_finish_hint:
    'The app now sets the light and tells you every day what to do.',
  shop_seeds: 'Seeds: {name}',
  shop_medium: '{medium}',
  shop_baskets: '{pots} plant baskets: printed (net_pot from 3d-druck/) or bought 2" net pots',
  shop_fertiliser: 'Liquid hydroponic fertiliser (one-part, for herbs and lettuce)',
  shop_syringe: 'A 5 ml syringe without needle for measuring (pharmacy)',
  shop_jug: 'A measuring jug',

  // Ratschläge
  refill_now:
    'Water is empty: mix {water} of tap water with {fert} of fertiliser and top up, {fillHint}.',
  refill_now_plain: 'Water is empty: top up with {water} of tap water, {fillHint}.',
  light_differs: 'In the {phase} phase, {plant} needs {hours} h of light at {brightness} %. Currently set: {setHours} h at {setBrightness} %.',
  air_too_cold: 'It’s too cold ({value}). Below 18 °C hardly anything grows. Move the garden somewhere warmer.',
  air_too_warm: 'It’s too warm ({value}). Keep the garden away from windows and radiators.',
  humidity_low: 'The air is very dry ({value}). Fine for herbs, but seedlings like it more humid.',
  humidity_high: 'The air is very humid ({value}). Air the room more often, otherwise mould may grow.',
  water_too_warm:
    'The water is too warm ({value}). Above 24 °C roots rot more easily. Move the garden away from heat sources.',
  time_not_set: 'The garden’s clock isn’t set. Connect again and the app will set it.',
  sensor_error: 'A sensor isn’t responding. Check that all plugs are firmly in place.',

  phase_keimung: 'Germination',
  phase_wachstum: 'Growth',
  phase_ernte: 'Harvest',

  litres: '{value} l',
  ml: '{value} ml',
  days_one: '{count} day',
  days_other: '{count} days',

  reminder_title: 'Your garden: {task}',
  reminder_body: 'Open the app to see what to do.',

  fert_none: 'no',
  sowing_text: '{medium}. Per pot: {seeds}, {depth}.',
  harvest_first: 'First harvest',
  error_rejected: 'The garden rejected “{cmd}”.',
  error_schedule_rejected: 'The garden rejected the schedule.',
  error_no_json: 'The garden sent a response that couldn’t be read.',
};

const dictionaries: Record<Language, Record<Key, string>> = { de, en };

function deviceLocale(): string {
  try {
    return Intl.DateTimeFormat().resolvedOptions().locale || 'en';
  } catch {
    return 'en';
  }
}

export function languageOf(localeTag: string): Language {
  return localeTag.toLowerCase().startsWith('de') ? 'de' : 'en';
}

let current: Language = languageOf(deviceLocale());

export function language(): Language {
  return current;
}

// Nur für Tests und Vorschauen. Pflanzenpläne werden beim ersten Zugriff in
// der dann gültigen Sprache geladen.
export function setLanguage(next: Language): void {
  current = next;
}

export function t(key: Key, values: Record<string, string | number> = {}): string {
  return dictionaries[current][key].replace(/\{(\w+)\}/g, (_, name: string) => String(values[name]));
}

// Platzhalter eines Textes, damit Tests prüfen können, dass beide Sprachen
// dieselben haben.
export function placeholders(language: Language, key: Key): string[] {
  return [...dictionaries[language][key].matchAll(/\{(\w+)\}/g)].map((match) => match[1]).sort();
}

export const KEYS = Object.keys(de) as Key[];

export function locale(): string {
  if (current === 'de') {
    return 'de-DE';
  }
  const device = deviceLocale();
  return device.toLowerCase().startsWith('en') ? device : 'en-GB';
}

// Dezimalkomma auf Deutsch, Punkt auf Englisch; höchstens die angegebene Zahl
// Nachkommastellen.
export function decimal(value: number, maxDigits = 1): string {
  const factor = 10 ** maxDigits;
  const text = String(Math.round(value * factor) / factor);
  return current === 'de' ? text.replace('.', ',') : text;
}

export const litres = (value: number) => t('litres', { value: decimal(value, 2) });
export const ml = (value: number) => t('ml', { value: decimal(value, 1) });
export const days = (count: number) => t(count === 1 ? 'days_one' : 'days_other', { count });
