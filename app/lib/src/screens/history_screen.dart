import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../garden_controller.dart';
import '../models.dart';

class _Metric {
  const _Metric(this.key, this.label, this.unit, this.color);
  final String key;
  final String label;
  final String unit;
  final Color color;
}

const _metrics = [
  _Metric('air_temp_c', 'Luft', '°C', Color(0xFFE0663A)),
  _Metric('humidity_pct', 'Luftfeuchte', '%', Color(0xFF2F7FD0)),
  _Metric('water_temp_c', 'Wasser', '°C', Color(0xFF1E9E8C)),
  _Metric('light_pct', 'Licht', '%', Color(0xFFD9A400)),
];

/// Verlauf der Sensorwerte der letzten 24 oder 48 Stunden.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.garden, required this.visible});
  final GardenController garden;
  final bool visible;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _hours = 24;
  _Metric _metric = _metrics.first;
  List<HistoryPoint>? _points;
  Object? _error;
  bool _loading = false;

  @override
  void didUpdateWidget(HistoryScreen old) {
    super.didUpdateWidget(old);
    if (widget.visible && !old.visible) _load();
  }

  @override
  void initState() {
    super.initState();
    if (widget.visible) _load();
  }

  Future<void> _load() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final pts = await widget.garden.loadHistory(_hours);
      if (mounted) setState(() => _points = pts);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pts = (_points ?? const <HistoryPoint>[])
        .where((p) => p.values[_metric.key] != null)
        .toList();
    final values = pts.map((p) => p.values[_metric.key]!).toList();
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 24, label: Text('24 Std')),
              ButtonSegment(value: 48, label: Text('48 Std')),
            ],
            selected: {_hours},
            onSelectionChanged: (v) {
              setState(() => _hours = v.first);
              _load();
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final m in _metrics)
                ChoiceChip(
                  label: Text(m.label),
                  selected: m == _metric,
                  onSelected: (_) => setState(() => _metric = m),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_loading && _points == null)
            const SizedBox(
              height: 240,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            Text('Verlauf konnte nicht geladen werden: $_error')
          else if (values.isEmpty)
            const SizedBox(
              height: 240,
              child: Center(child: Text('Noch keine Messwerte')),
            )
          else ...[
            Row(
              children: [
                _Stat('Aktuell', values.last, _metric.unit),
                _Stat('Min', values.reduce(math.min), _metric.unit),
                _Stat('Max', values.reduce(math.max), _metric.unit),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 240,
              child: CustomPaint(
                painter: _ChartPainter(
                  points: pts,
                  metric: _metric,
                  textStyle: theme.textTheme.bodySmall!,
                  gridColor: theme.colorScheme.outlineVariant,
                ),
                size: Size.infinite,
              ),
            ),
            if (_loading) const LinearProgressIndicator(minHeight: 2),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, this.unit);
  final String label;
  final double value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        children: [
          Text(label, style: t.labelMedium),
          Text(
            '${value.toStringAsFixed(unit == '%' ? 0 : 1)} $unit',
            style: t.titleLarge,
          ),
        ],
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.points,
    required this.metric,
    required this.textStyle,
    required this.gridColor,
  });

  final List<HistoryPoint> points;
  final _Metric metric;
  final TextStyle textStyle;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 36.0, bottom = 20.0;
    final w = size.width - left, h = size.height - bottom;
    final vals = points.map((p) => p.values[metric.key]!).toList();
    var lo = vals.reduce(math.min), hi = vals.reduce(math.max);
    final pad = math.max((hi - lo) * 0.15, 0.5);
    lo -= pad;
    hi += pad;
    final t0 = points.first.time.millisecondsSinceEpoch.toDouble();
    final t1 = math.max(
      points.last.time.millisecondsSinceEpoch.toDouble(),
      t0 + 1,
    );
    double x(DateTime t) =>
        left + (t.millisecondsSinceEpoch - t0) / (t1 - t0) * w;
    double y(double v) => h - (v - lo) / (hi - lo) * h;

    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    void label(String s, Offset at, {bool right = false}) {
      final tp = TextPainter(
        text: TextSpan(text: s, style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, right ? at - Offset(tp.width, tp.height / 2) : at);
    }

    for (var i = 0; i <= 4; i++) {
      final v = lo + (hi - lo) * i / 4;
      final yy = y(v);
      canvas.drawLine(Offset(left, yy), Offset(size.width, yy), grid);
      label(
        v.toStringAsFixed(hi - lo < 5 ? 1 : 0),
        Offset(left - 4, yy),
        right: true,
      );
    }
    // Zeitachse: alle 6 Stunden.
    final start = points.first.time;
    var tick = DateTime(
      start.year,
      start.month,
      start.day,
      (start.hour ~/ 6 + 1) * 6,
    );
    while (tick.isBefore(points.last.time)) {
      final xx = x(tick);
      canvas.drawLine(Offset(xx, 0), Offset(xx, h), grid);
      label(
        '${tick.hour.toString().padLeft(2, '0')}:00',
        Offset(xx - 14, h + 4),
      );
      tick = tick.add(const Duration(hours: 6));
    }

    final path = Path();
    final fill = Path();
    for (var i = 0; i < points.length; i++) {
      final o = Offset(x(points[i].time), y(vals[i]));
      if (i == 0) {
        path.moveTo(o.dx, o.dy);
        fill.moveTo(o.dx, h);
      }
      if (i > 0) path.lineTo(o.dx, o.dy);
      fill.lineTo(o.dx, o.dy);
    }
    fill
      ..lineTo(x(points.last.time), h)
      ..close();
    canvas.drawPath(
      fill,
      Paint()..color = metric.color.withValues(alpha: 0.12),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = metric.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.points != points ||
      old.metric != metric ||
      old.gridColor != gridColor;
}
