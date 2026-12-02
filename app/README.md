**Deutsch** · [English](README.en.md)

# Gastrogarden – App

Handy-App für Android und iOS. Sie verbindet sich per Bluetooth LE mit dem Garten und führt auch
Einsteiger ohne Vorwissen vom Säen bis zur Ernte. Aufbau, Gestaltung und Bilder stammen aus
[Zweitblüte](https://github.com/mwolf1989/zweitbluete).

![Screenshots mit dem Demo-Garten](docs/screenshots.png)

## Was die App kann

- **Pflanze starten:** Pflanze aussuchen, Einkaufsliste ansehen, dann jeder Handgriff am Starttag auf
  einer eigenen Seite (Behälter füllen, Kokos-Quelltöpfe quellen lassen, säen, einsetzen).
- **Was ist zu tun?** Jeden Tag die fälligen Aufgaben mit „Erledigt“-Knopf: keimt es, vereinzeln,
  neue Phase, Wochen-Check, Ernte. Ist das Wasser leer, steht da, wie viel Wasser und wie viele
  Milliliter Dünger nachzufüllen sind.
- **Licht nach Plan:** Die App stellt Dauer und Helligkeit des Lichts selbst passend zur Phase ein.
  Nur die Einschaltzeit wählt man selbst. Wer will, stellt alles von Hand ein.
- **Ampel:** Luft, Luftfeuchte, Wassertemperatur und Wasserstand mit gut / geht so / kritisch und
  einem Hinweis, was zu tun ist.
- **Erinnerungen:** Lokale Mitteilungen am Tag einer Aufgabe um 18 Uhr, auch wenn die App zu ist.
- **Uhrzeit:** Bei jeder Verbindung stellt die App Uhr und Zeitzone samt Sommerzeitregel am Gerät.
- **Demo-Garten** zum Ausprobieren ohne Hardware.

Der Plan und die erledigten Aufgaben liegen auf dem Handy, das Gerät kennt nur Licht und Sensoren.

## Pflanzenpläne

`assets/plans.json`, eigene Werte, die für beide Gartengrößen gelten:
Kresse (Testlauf, 7 Tage), Basilikum, Pflücksalat, Rucola, Petersilie, Schnittlauch.
Jeder Plan hat Phasen mit Lichtstunden, Helligkeit, Düngerstärke und Wasserstand. Die
Düngermengen rechnet die App aus der Dosis auf der Flasche (ml pro Liter), die man einmal einträgt.

Gesät wird in Kokos-Quelltöpfe im gedruckten Pflanzkorb (`net_pot`, siehe `3d-druck/`). Zum Start
kommt etwa 1 l Nährlösung hinein, sodass der Quelltopf unten im Wasser steht; danach sinkt der Pegel
wie bei Kratky gewollt.

Füllmengen stehen je Gartengröße unter `tanks`: `gn16` (GN 1/6, Kratky, 2 Körbe) und `gn12` (GN 1/2 mit
Pumpe, 8 Körbe, siehe [`docs/grosse-version.md`](../docs/grosse-version.md)). Die App nimmt die große Wanne,
sobald der Garten beim Verbinden eine Pumpe meldet, und merkt sich die Größe. Dann zeigt sie auch eine
Kachel „Pumpe“.

Noch zu prüfen: bei welcher Restmenge der Schwimmer „leer“ meldet (`emptyAtLitres`, angenommen
0,25 l bzw. 2 l) und die Füllmengen in `fill` (klein 1,0 / 0,75 / 0,6 l, groß 7 / 6 / 5,5 l), am besten
mit Messbecher am echten Behälter.

## Protokoll

Siehe [`firmware/docs/BLE.md`](../firmware/docs/BLE.md). Die App nutzt Status (Lesen und Notify),
Command (`time`, `light`), Schedule (Licht und Temperaturwarnung) und liest bei jedem Schreibzugriff
das Ergebnis zurück. Ist das Handy nicht gekoppelt, erklärt die App, wie man den Kopplungsmodus startet.

## Bauen

Wie bei Zweitblüte: Node.js 20 oder neuer, für iOS Xcode und CocoaPods, für Android Java 17 und das
Android SDK. Bluetooth geht weder in Expo Go noch im Simulator; dort läuft nur der Demo-Garten.

```bash
cd app
npm install
npm test             # Logik: Pläne, Ratschläge, Protokoll
npm run typecheck
npm run lint
npx expo run:ios     # bzw. run:android
```

Für ein echtes iPhone die eigene Apple-Team-ID in `app/.env.local` eintragen (`APPLE_TEAM_ID=…`).

## Aufbau

| Datei | Inhalt |
|---|---|
| `App.tsx` | Bildschirme, Licht automatisch nach Plan, Erinnerungen |
| `src/protocol.ts` | UUIDs, JSON, Zeitplan, POSIX-Zeitzone |
| `src/ble.ts`, `src/useGarden.ts` | Suchen, Verbinden, Lesen und Schreiben |
| `src/demo.ts` | Demo-Garten |
| `src/plants/plans.ts` | Pflanzenpläne, Phasen, Mengen, Aufgaben |
| `src/plants/advice.ts` | „Was ist zu tun?“ |
| `src/plants/useGrowing.ts` | Plan und erledigte Aufgaben auf dem Handy |
| `src/screens/` | Suche, Garten, Pflanze starten |
| `src/i18n.ts` | Alle Texte auf Deutsch und Englisch |

## Sprachen

Die App spricht Deutsch und Englisch und richtet sich nach der Sprache des Handys:
Deutsch, wenn das Handy auf Deutsch steht, sonst Englisch. Texte der Oberfläche stehen in
`src/i18n.ts`, die der Pflanzenpläne in `assets/plans.json` als `{"de": …, "en": …}`. Ein
Test (`src/i18n.test.ts`) prüft, dass jeder Text in beiden Sprachen da ist und dieselben
Platzhalter hat. Die Bluetooth-Abfrage unter iOS ist über `locales/` übersetzt.


## Noch offen

- Eigene Pläne anlegen wie in Zweitblüte.
- Eigenes App-Icon; vorerst das von Zweitblüte.
