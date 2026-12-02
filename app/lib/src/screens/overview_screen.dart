import 'package:flutter/material.dart';

import '../garden_controller.dart';
import '../garden_link.dart';
import '../models.dart';

/// Übersicht: Warnungen, Sensorwerte und Lichtsteuerung.
class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key, required this.garden});

  final GardenController garden;

  @override
  Widget build(BuildContext context) {
    final st = garden.status;
    if (st == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final s = st.sensors;
    return RefreshIndicator(
      onRefresh: garden.refresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final a in st.alerts) _AlertCard(code: a, garden: garden),
          _LightCard(garden: garden, light: st.light),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth > 560 ? 4 : 2;
              final tiles = [
                if (s.airTempC != null)
                  _SensorTile(
                    Icons.thermostat,
                    'Luft',
                    '${s.airTempC!.toStringAsFixed(1)} °C',
                  ),
                if (s.humidityPct != null)
                  _SensorTile(
                    Icons.water_drop_outlined,
                    'Luftfeuchte',
                    '${s.humidityPct!.round()} %',
                  ),
                if (s.waterTempC != null)
                  _SensorTile(
                    Icons.pool,
                    'Wasser',
                    '${s.waterTempC!.toStringAsFixed(1)} °C',
                  ),
                if (s.waterEmpty != null)
                  _SensorTile(
                    s.waterEmpty!
                        ? Icons.warning_amber
                        : Icons.check_circle_outline,
                    'Wasserstand',
                    s.waterEmpty! ? 'Leer' : 'OK',
                    warn: s.waterEmpty!,
                  ),
                if (s.lightLux != null)
                  _SensorTile(
                    Icons.wb_sunny_outlined,
                    'Helligkeit',
                    '${s.lightLux!.round()} lx',
                  ),
              ];
              return GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.5,
                children: tiles,
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            'Firmware ${st.firmware} · läuft seit ${_uptime(st.uptimeS)}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  static String _uptime(int s) {
    final d = s ~/ 86400, h = (s % 86400) ~/ 3600, m = (s % 3600) ~/ 60;
    if (d > 0) return '$d T $h Std';
    if (h > 0) return '$h Std $m Min';
    return '$m Min';
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.code, required this.garden});
  final String code;
  final GardenController garden;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final demoRefill = code == 'water_low' && garden.link is DemoGardenLink;
    return Card(
      color: cs.errorContainer,
      child: ListTile(
        leading: Icon(Icons.warning_amber, color: cs.onErrorContainer),
        title: Text(
          alertText(code),
          style: TextStyle(color: cs.onErrorContainer),
        ),
        trailing: demoRefill
            ? TextButton(
                onPressed: garden.demoRefill,
                child: const Text('Aufgefüllt'),
              )
            : null,
      ),
    );
  }
}

class _LightCard extends StatefulWidget {
  const _LightCard({required this.garden, required this.light});
  final GardenController garden;
  final LightState light;

  @override
  State<_LightCard> createState() => _LightCardState();
}

class _LightCardState extends State<_LightCard> {
  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final l = widget.light;
    final g = widget.garden;
    final theme = Theme.of(context);
    final auto = l.mode == ControlMode.auto;
    final brightness = _dragValue ?? l.brightnessPct.toDouble();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  l.on ? Icons.lightbulb : Icons.lightbulb_outline,
                  color: l.on ? Colors.amber.shade600 : theme.disabledColor,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Licht', style: theme.textTheme.titleMedium),
                      Text(
                        '${l.on ? 'An, ${l.brightnessPct} %' : 'Aus'} · '
                        '${auto ? 'nach Zeitplan' : 'manuell bis zum nächsten Schaltpunkt'}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: l.on,
                  onChanged: g.busy ? null : (v) => g.setLight(on: v),
                ),
              ],
            ),
            Row(
              children: [
                const Icon(Icons.brightness_low, size: 20),
                Expanded(
                  child: Slider(
                    value: brightness.clamp(0, 100),
                    max: 100,
                    divisions: 20,
                    label: '${brightness.round()} %',
                    onChanged: (v) => setState(() => _dragValue = v),
                    onChangeEnd: (v) async {
                      await g.setLight(on: true, brightnessPct: v.round());
                      if (mounted) setState(() => _dragValue = null);
                    },
                  ),
                ),
                const Icon(Icons.brightness_high, size: 20),
              ],
            ),
            if (!auto)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: g.busy ? null : g.setLightAuto,
                  icon: const Icon(Icons.schedule),
                  label: const Text('Zurück zum Zeitplan'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SensorTile extends StatelessWidget {
  const _SensorTile(this.icon, this.label, this.value, {this.warn = false});
  final IconData icon;
  final String label;
  final String value;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: warn ? cs.errorContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: warn ? cs.onErrorContainer : cs.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.labelMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: theme.textTheme.headlineSmall),
            ),
          ],
        ),
      ),
    );
  }
}
