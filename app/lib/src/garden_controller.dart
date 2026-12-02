import 'dart:async';

import 'package:flutter/foundation.dart';

import 'garden_link.dart';
import 'models.dart';

/// Hält den Zustand eines verbundenen Gartens für die Oberfläche.
class GardenController extends ChangeNotifier {
  GardenController(this.link) {
    _sub = link.statusChanged.listen((_) => _scheduleRefresh());
    // Rückfall, falls Notifications ausbleiben.
    _poll = Timer.periodic(const Duration(seconds: 15), (_) => refresh());
    link.disconnected.then((_) {
      connected = false;
      _notify();
    });
    refresh().then((_) {
      if (link.setupError != null) {
        error = 'Uhrzeit setzen fehlgeschlagen: ${link.setupError}';
        _notify();
      }
    });
    loadSchedule();
  }

  final GardenLink link;
  late final StreamSubscription<void> _sub;
  late final Timer _poll;
  Timer? _debounce;
  bool _disposed = false;

  GardenStatus? status;
  Schedule? schedule;
  String? error;
  bool connected = true;
  bool busy = false;

  void _scheduleRefresh() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), refresh);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> refresh() async {
    if (!connected) return;
    try {
      status = await link.readStatus();
      error = null;
    } catch (e) {
      error = 'Status konnte nicht gelesen werden: $e';
    }
    _notify();
  }

  Future<void> loadSchedule() async {
    try {
      schedule = await link.readSchedule();
    } catch (e) {
      error = 'Zeitplan konnte nicht gelesen werden: $e';
    }
    _notify();
  }

  Future<bool> _run(Future<void> Function() action, String what) async {
    busy = true;
    _notify();
    try {
      await action();
      error = null;
      return true;
    } catch (e) {
      error = '$what fehlgeschlagen: $e';
      return false;
    } finally {
      busy = false;
      await refresh();
    }
  }

  Future<bool> setLight({bool? on, int? brightnessPct}) => _run(
    () => link.command({
      'cmd': 'light',
      'on': ?on,
      'brightness_pct': ?brightnessPct,
      'mode': 'manual',
    }),
    'Licht schalten',
  );

  Future<bool> setLightAuto() =>
      _run(() => link.command({'cmd': 'light', 'mode': 'auto'}), 'Automatik');

  /// Nur im Demo-Garten: Wasser auffüllen.
  Future<bool> demoRefill() =>
      _run(() => link.command({'cmd': 'demo_refill'}), 'Auffüllen');

  Future<bool> saveSchedule(Schedule s) => _run(() async {
    await link.writeSchedule(s);
    schedule = s;
  }, 'Zeitplan speichern');

  Future<List<HistoryPoint>> loadHistory(int hours) =>
      link.readHistory(hours: hours);

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    _poll.cancel();
    _sub.cancel();
    link.close();
    super.dispose();
  }
}
