#pragma once
// Hardwareunabhängige Logik: Lichtkurve und Pumpenplan.
// Ohne Arduino-Abhängigkeiten, damit sie mit `pio test -e native` auf dem PC testbar ist.
#include <stdint.h>

namespace garden {

constexpr uint16_t MINUTES_PER_DAY = 24 * 60;

struct LightSchedule {
  bool enabled = true;
  uint16_t onMinute = 6 * 60;     // Einschaltzeit, Minuten seit Mitternacht (06:00)
  uint16_t offMinute = 22 * 60;   // Ausschaltzeit (22:00); darf vor onMinute liegen (über Mitternacht)
  uint16_t rampMinutes = 30;      // Sonnenaufgang/-untergang: lineares Dimmen
};

// Helligkeitsfaktor 0.0 … 1.0 für eine Tageszeit in Sekunden seit Mitternacht.
// Berücksichtigt Zeitpläne über Mitternacht und Rampen an beiden Enden.
float lightFactor(const LightSchedule& s, uint32_t secondOfDay);

// Liegt die Tageszeit zwischen Ein- und Ausschaltzeit? Unabhängig von Helligkeit und "enabled".
bool isDaytime(const LightSchedule& s, uint32_t secondOfDay);

struct PumpSchedule {
  bool enabled = true;
  uint32_t intervalMinutes = 60;  // alle 60 min …
  uint32_t durationSeconds = 30;  // … für 30 s pumpen
  uint32_t maxRunSeconds = 300;   // harte Obergrenze pro Lauf (auch für manuelle Läufe)
  bool dayOnly = false;           // true: automatische Läufe nur, solange der Lichtplan "Tag" sagt (nachts Ruhe)
};

enum class PumpBlock : uint8_t { None = 0, Disabled, WaterLow, Night };

// Zustandsautomat für die Pumpe. Zeiten in Sekunden seit Start (monoton).
class PumpController {
 public:
  explicit PumpController(const PumpSchedule& s) : sched_(s) {}
  void setSchedule(const PumpSchedule& s) { sched_ = s; }

  // Manuell für `seconds` starten (auf maxRunSeconds begrenzt). false, wenn blockiert.
  bool startManual(uint32_t now, uint32_t seconds, bool waterOk);
  void stop(uint32_t now);

  // Zyklisch aufrufen. Gibt zurück, ob die Pumpe laufen soll.
  // isDay: Lichtplan im Tagabschnitt (nur mit dayOnly wirksam). Ein laufender Lauf endet trotzdem regulär.
  bool update(uint32_t now, bool waterOk, bool isDay = true);

  bool running() const { return running_; }
  PumpBlock block() const { return block_; }
  uint32_t lastRunStart() const { return lastStart_; }
  bool hasRun() const { return hasRun_; }
  uint32_t secondsUntilNext(uint32_t now) const;

 private:
  PumpSchedule sched_;
  bool running_ = false;
  bool hasRun_ = false;
  uint32_t lastStart_ = 0;
  uint32_t stopAt_ = 0;
  uint32_t lastAutoStart_ = 0;
  bool autoStarted_ = false;
  PumpBlock block_ = PumpBlock::None;
};

// "HH:MM" -> Minuten seit Mitternacht. -1 bei ungültiger Eingabe.
int parseHHMM(const char* s);
// Minuten -> "HH:MM" (buf mindestens 6 Zeichen)
void formatHHMM(uint16_t minutes, char* buf);

}  // namespace garden
