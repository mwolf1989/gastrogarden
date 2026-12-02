import 'package:flutter/material.dart';

import '../garden_controller.dart';
import '../models.dart';

/// Zeitplan für das Licht und Warnschwelle für die Temperatur.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key, required this.garden});
  final GardenController garden;

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  Schedule? _draft;

  Schedule? get _current => _draft ?? widget.garden.schedule;
  bool get _dirty => _draft != null;

  void _edit(Schedule s) => setState(() => _draft = s);

  Future<void> _pickTime(DayTime t, void Function(DayTime) set) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: t.hour, minute: t.minute),
      builder: (c, child) => MediaQuery(
        data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) set(DayTime(picked.hour * 60 + picked.minute));
  }

  Future<void> _save() async {
    final ok = await widget.garden.saveSchedule(_draft!);
    if (!mounted) return;
    if (ok) setState(() => _draft = null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Zeitplan gespeichert' : 'Speichern fehlgeschlagen'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _current;
    if (s == null) return const Center(child: CircularProgressIndicator());
    final theme = Theme.of(context);
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Text('Licht', style: theme.textTheme.titleMedium),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.wb_twilight),
                  title: const Text('Einschalten'),
                  trailing: Text(
                    s.lightOn.toString(),
                    style: theme.textTheme.titleMedium,
                  ),
                  onTap: () => _pickTime(
                    s.lightOn,
                    (t) => _edit(s.copyWith(lightOn: t)),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.nightlight_outlined),
                  title: const Text('Ausschalten'),
                  trailing: Text(
                    s.lightOff.toString(),
                    style: theme.textTheme.titleMedium,
                  ),
                  onTap: () => _pickTime(
                    s.lightOff,
                    (t) => _edit(s.copyWith(lightOff: t)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    '${s.photoperiodHours.toStringAsFixed(s.photoperiodHours % 1 == 0 ? 0 : 1)} Stunden Licht pro Tag'
                    '${s.photoperiodHours > 18 ? ' – viel; die meisten Kräuter mögen 14 bis 16 Stunden.' : ''}',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                _SliderTile(
                  icon: Icons.brightness_6,
                  label: 'Helligkeit',
                  value: s.brightnessPct.toDouble(),
                  min: 5,
                  max: 100,
                  divisions: 19,
                  format: (v) => '${v.round()} %',
                  onChanged: (v) => _edit(s.copyWith(brightnessPct: v.round())),
                ),
                _SliderTile(
                  icon: Icons.gradient,
                  label: 'Sonnenaufgang / -untergang',
                  value: s.sunriseMin.toDouble(),
                  max: 60,
                  divisions: 12,
                  format: (v) => v == 0 ? 'aus' : '${v.round()} Min',
                  onChanged: (v) => _edit(s.copyWith(sunriseMin: v.round())),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Warnungen', style: theme.textTheme.titleMedium),
          Card(
            child: _SliderTile(
              icon: Icons.thermostat,
              label: 'Warnen ab Lufttemperatur',
              value: s.alertMaxTempC,
              min: 20,
              max: 40,
              divisions: 20,
              format: (v) => '${v.round()} °C',
              onChanged: (v) =>
                  _edit(s.copyWith(alertMaxTempC: v.roundToDouble())),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Bei „Wasser leer“ warnt der Garten immer, das braucht keine Einstellung.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
      floatingActionButton: _dirty
          ? FloatingActionButton.extended(
              onPressed: widget.garden.busy ? null : _save,
              icon: const Icon(Icons.save),
              label: const Text('Speichern'),
            )
          : null,
      bottomNavigationBar: _dirty
          ? Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                heightFactor: 1,
                child: TextButton(
                  onPressed: () => setState(() => _draft = null),
                  child: const Text('Verwerfen'),
                ),
              ),
            )
          : null,
    );
  }
}

class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.format,
    required this.onChanged,
    this.min = 0,
    required this.max,
    this.divisions,
  });

  final IconData icon;
  final String label;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final String Function(double) format;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon),
              const SizedBox(width: 16),
              Expanded(child: Text(label)),
              Text(
                format(value),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            label: format(value),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
