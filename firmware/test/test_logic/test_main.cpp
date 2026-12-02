#include <unity.h>
#include "garden_logic.h"

using namespace garden;

void setUp() {}
void tearDown() {}

static uint32_t t(int h, int m, int s = 0) { return h * 3600 + m * 60 + s; }

void test_light_day_schedule() {
  LightSchedule s; s.onMinute = 6 * 60; s.offMinute = 22 * 60; s.rampMinutes = 30;
  TEST_ASSERT_EQUAL_FLOAT(0.0f, lightFactor(s, t(5, 59)));
  TEST_ASSERT_EQUAL_FLOAT(0.0f, lightFactor(s, t(6, 0)));
  TEST_ASSERT_FLOAT_WITHIN(0.001f, 0.5f, lightFactor(s, t(6, 15)));
  TEST_ASSERT_EQUAL_FLOAT(1.0f, lightFactor(s, t(12, 0)));
  TEST_ASSERT_FLOAT_WITHIN(0.001f, 0.5f, lightFactor(s, t(21, 45)));
  TEST_ASSERT_EQUAL_FLOAT(0.0f, lightFactor(s, t(22, 0)));
  TEST_ASSERT_EQUAL_FLOAT(0.0f, lightFactor(s, t(23, 30)));
}

void test_light_over_midnight() {
  LightSchedule s; s.onMinute = 20 * 60; s.offMinute = 4 * 60; s.rampMinutes = 0;
  TEST_ASSERT_EQUAL_FLOAT(1.0f, lightFactor(s, t(23, 0)));
  TEST_ASSERT_EQUAL_FLOAT(1.0f, lightFactor(s, t(1, 0)));
  TEST_ASSERT_EQUAL_FLOAT(0.0f, lightFactor(s, t(12, 0)));
}

void test_light_ramp_clamped_and_disabled() {
  LightSchedule s; s.onMinute = 600; s.offMinute = 660; s.rampMinutes = 120;  // 1 h Phase, Rampe zu lang
  TEST_ASSERT_FLOAT_WITHIN(0.001f, 1.0f, lightFactor(s, t(10, 30)));
  s.enabled = false;
  TEST_ASSERT_EQUAL_FLOAT(0.0f, lightFactor(s, t(10, 30)));
}

void test_pump_interval() {
  PumpSchedule ps; ps.intervalMinutes = 10; ps.durationSeconds = 20;
  PumpController p(ps);
  TEST_ASSERT_TRUE(p.update(0, true));     // erster Lauf sofort
  TEST_ASSERT_TRUE(p.update(19, true));
  TEST_ASSERT_FALSE(p.update(20, true));   // nach 20 s aus
  TEST_ASSERT_FALSE(p.update(599, true));
  TEST_ASSERT_TRUE(p.update(600, true));   // nächster Lauf nach 10 min
}

void test_pump_dry_run_protection() {
  PumpSchedule ps; ps.intervalMinutes = 10; ps.durationSeconds = 20;
  PumpController p(ps);
  TEST_ASSERT_TRUE(p.update(0, true));
  TEST_ASSERT_FALSE(p.update(5, false));   // Wasser weg -> sofort aus
  TEST_ASSERT_EQUAL(PumpBlock::WaterLow, p.block());
  TEST_ASSERT_FALSE(p.startManual(6, 10, false));
}

void test_pump_manual_capped() {
  PumpSchedule ps; ps.enabled = false; ps.maxRunSeconds = 60;
  PumpController p(ps);
  TEST_ASSERT_TRUE(p.startManual(100, 1000, true));
  TEST_ASSERT_TRUE(p.update(159, true));
  TEST_ASSERT_FALSE(p.update(160, true));
}

void test_pump_day_only() {
  PumpSchedule ps; ps.intervalMinutes = 10; ps.durationSeconds = 20; ps.dayOnly = true;
  PumpController p(ps);
  TEST_ASSERT_FALSE(p.update(0, true, false));   // Nacht: kein Lauf
  TEST_ASSERT_EQUAL(PumpBlock::Night, p.block());
  TEST_ASSERT_TRUE(p.update(100, true, true));   // Tag beginnt: gleich ein Lauf
  TEST_ASSERT_TRUE(p.update(110, true, false));  // laufender Lauf endet regulär
  TEST_ASSERT_FALSE(p.update(120, true, false));
  TEST_ASSERT_FALSE(p.update(800, true, false)); // nachts kein neuer Lauf
  TEST_ASSERT_TRUE(p.startManual(801, 5, true)); // von Hand geht immer
  TEST_ASSERT_FALSE(p.update(850, true, false)); // Handlauf vorbei
  ps.dayOnly = false; p.setSchedule(ps);
  TEST_ASSERT_TRUE(p.update(900, true, false));  // ohne dayOnly auch nachts
}

void test_daytime() {
  LightSchedule s; s.onMinute = 6 * 60; s.offMinute = 22 * 60; s.rampMinutes = 30; s.enabled = false;
  TEST_ASSERT_FALSE(isDaytime(s, t(5, 59)));
  TEST_ASSERT_TRUE(isDaytime(s, t(6, 0)));
  TEST_ASSERT_TRUE(isDaytime(s, t(21, 59)));
  TEST_ASSERT_FALSE(isDaytime(s, t(22, 0)));
}

void test_hhmm() {
  TEST_ASSERT_EQUAL(390, parseHHMM("06:30"));
  TEST_ASSERT_EQUAL(390, parseHHMM("6:30"));
  TEST_ASSERT_EQUAL(-1, parseHHMM("24:00"));
  TEST_ASSERT_EQUAL(-1, parseHHMM("12:3"));
  TEST_ASSERT_EQUAL(-1, parseHHMM("abc"));
  char buf[6]; formatHHMM(1325, buf);
  TEST_ASSERT_EQUAL_STRING("22:05", buf);
}

int main() {
  UNITY_BEGIN();
  RUN_TEST(test_light_day_schedule);
  RUN_TEST(test_light_over_midnight);
  RUN_TEST(test_light_ramp_clamped_and_disabled);
  RUN_TEST(test_pump_interval);
  RUN_TEST(test_pump_dry_run_protection);
  RUN_TEST(test_pump_manual_capped);
  RUN_TEST(test_pump_day_only);
  RUN_TEST(test_daytime);
  RUN_TEST(test_hhmm);
  return UNITY_END();
}
