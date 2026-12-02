import 'package:flutter/material.dart';

import '../garden_controller.dart';

/// Einstellungen des Geräts: Name und optional WLAN (für Home Assistant/MQTT).
Future<void> showSettingsSheet(BuildContext context, GardenController g) =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _SettingsSheet(garden: g),
    );

class _SettingsSheet extends StatefulWidget {
  const _SettingsSheet({required this.garden});
  final GardenController garden;

  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  final _name = TextEditingController();
  final _ssid = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.garden.link.readSettings().then(
      (s) {
        if (!mounted) return;
        setState(() {
          _name.text = (s['name'] ?? '').toString();
          _ssid.text = (s['wifi_ssid'] ?? '').toString();
          _loading = false;
        });
      },
      onError: (Object e) {
        if (mounted) setState(() => _error = '$e');
      },
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _ssid.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.garden.link.writeSettings({
        'name': _name.text.trim(),
        'wifi_ssid': _ssid.text.trim(),
        if (_pass.text.isNotEmpty) 'wifi_pass': _pass.text,
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _error = 'Speichern fehlgeschlagen: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: _loading && _error == null
          ? const SizedBox(
              height: 160,
              child: Center(child: CircularProgressIndicator()),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Einstellungen', style: theme.textTheme.titleLarge),
                const SizedBox(height: 16),
                TextField(
                  controller: _name,
                  decoration: const InputDecoration(
                    labelText: 'Name des Gartens',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                Text('WLAN (optional)', style: theme.textTheme.titleSmall),
                Text(
                  'Nur nötig für Home Assistant. Die App selbst braucht kein WLAN.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _ssid,
                  decoration: const InputDecoration(
                    labelText: 'WLAN-Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _pass,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'WLAN-Passwort (leer = unverändert)',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Speichere …' : 'Speichern'),
                ),
              ],
            ),
    );
  }
}
