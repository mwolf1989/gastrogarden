#include "garden_logic.h"

namespace garden {

static constexpr uint32_t SECONDS_PER_DAY = 86400;

float lightFactor(const LightSchedule& s, uint32_t secondOfDay) {
  if (!s.enabled) return 0.0f;
  secondOfDay %= SECONDS_PER_DAY;
  const uint32_t on = (uint32_t)(s.onMinute % MINUTES_PER_DAY) * 60;
  const uint32_t off = (uint32_t)(s.offMinute % MINUTES_PER_DAY) * 60;
  if (on == off) return 0.0f;  // leerer Zeitraum

  // Länge der Hellphase und Position darin, Mitternacht-sicher
  const uint32_t len = (off + SECONDS_PER_DAY - on) % SECONDS_PER_DAY;
  const uint32_t pos = (secondOfDay + SECONDS_PER_DAY - on) % SECONDS_PER_DAY;
  if (pos >= len) return 0.0f;

  uint32_t ramp = (uint32_t)s.rampMinutes * 60;
  if (ramp * 2 > len) ramp = len / 2;  // Rampen dürfen sich nicht überlappen
  if (ramp == 0) return 1.0f;

  if (pos < ramp) return (float)pos / (float)ramp;
  const uint32_t remaining = len - pos;
  if (remaining < ramp) return (float)remaining / (float)ramp;
  return 1.0f;
}

bool isDaytime(const LightSchedule& s, uint32_t secondOfDay) {
  LightSchedule on = s;
  on.enabled = true;
  on.rampMinutes = 0;
  return lightFactor(on, secondOfDay) > 0.0f;
}

bool PumpController::startManual(uint32_t now, uint32_t seconds, bool waterOk) {
  if (!waterOk) {
    block_ = PumpBlock::WaterLow;
    return false;
  }
  if (seconds == 0) return false;
  if (seconds > sched_.maxRunSeconds) seconds = sched_.maxRunSeconds;
  running_ = true;
  hasRun_ = true;
  lastStart_ = now;
  stopAt_ = now + seconds;
  block_ = PumpBlock::None;
  return true;
}

void PumpController::stop(uint32_t) { running_ = false; }

bool PumpController::update(uint32_t now, bool waterOk, bool isDay) {
  // Trockenlaufschutz hat immer Vorrang
  if (!waterOk) {
    running_ = false;
    block_ = PumpBlock::WaterLow;
    return false;
  }
  if (block_ == PumpBlock::WaterLow) block_ = PumpBlock::None;

  if (running_) {
    if ((int32_t)(now - stopAt_) >= 0 || now - lastStart_ >= sched_.maxRunSeconds) running_ = false;
    return running_;
  }

  if (!sched_.enabled || sched_.intervalMinutes == 0 || sched_.durationSeconds == 0) {
    block_ = sched_.enabled ? PumpBlock::None : PumpBlock::Disabled;
    return false;
  }
  if (sched_.dayOnly && !isDay) {
    block_ = PumpBlock::Night;
    return false;
  }
  block_ = PumpBlock::None;

  const uint32_t interval = sched_.intervalMinutes * 60;
  // Erster automatischer Lauf direkt nach dem Start, danach im Intervall
  if (!autoStarted_ || now - lastAutoStart_ >= interval) {
    autoStarted_ = true;
    lastAutoStart_ = now;
    uint32_t d = sched_.durationSeconds;
    if (d > sched_.maxRunSeconds) d = sched_.maxRunSeconds;
    running_ = true;
    hasRun_ = true;
    lastStart_ = now;
    stopAt_ = now + d;
  }
  return running_;
}

uint32_t PumpController::secondsUntilNext(uint32_t now) const {
  if (!sched_.enabled || sched_.intervalMinutes == 0) return 0;
  if (!autoStarted_) return 0;
  const uint32_t interval = sched_.intervalMinutes * 60;
  const uint32_t elapsed = now - lastAutoStart_;
  return elapsed >= interval ? 0 : interval - elapsed;
}

int parseHHMM(const char* s) {
  if (!s) return -1;
  int h = 0, m = 0, i = 0, digits = 0;
  while (s[i] >= '0' && s[i] <= '9') { h = h * 10 + (s[i] - '0'); i++; digits++; }
  if (digits < 1 || digits > 2 || s[i] != ':') return -1;
  i++;
  digits = 0;
  while (s[i] >= '0' && s[i] <= '9') { m = m * 10 + (s[i] - '0'); i++; digits++; }
  if (digits != 2 || s[i] != '\0') return -1;
  if (h > 23 || m > 59) return -1;
  return h * 60 + m;
}

void formatHHMM(uint16_t minutes, char* buf) {
  minutes %= MINUTES_PER_DAY;
  const uint16_t h = minutes / 60, m = minutes % 60;
  buf[0] = '0' + h / 10; buf[1] = '0' + h % 10; buf[2] = ':';
  buf[3] = '0' + m / 10; buf[4] = '0' + m % 10; buf[5] = '\0';
}

}  // namespace garden
