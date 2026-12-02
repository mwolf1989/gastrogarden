import 'package:flutter/material.dart';

import 'src/garden_controller.dart';
import 'src/garden_link.dart';
import 'src/screens/connect_screen.dart';
import 'src/screens/home_screen.dart';

void main() => runApp(const SmartGardenApp());

class SmartGardenApp extends StatefulWidget {
  const SmartGardenApp({super.key, this.enableBle = true});

  /// In Widget-Tests aus, weil es dort keinen Bluetooth-Adapter gibt.
  final bool enableBle;

  @override
  State<SmartGardenApp> createState() => _SmartGardenAppState();
}

class _SmartGardenAppState extends State<SmartGardenApp> {
  GardenController? _garden;

  void _onConnected(GardenLink link) =>
      setState(() => _garden = GardenController(link));

  void _disconnect() {
    final old = _garden;
    setState(() => _garden = null);
    // Erst nach dem Umbau entsorgen, wenn niemand mehr zuhört.
    WidgetsBinding.instance.addPostFrameCallback((_) => old?.dispose());
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme(Brightness b) => ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF3B8F4A),
        brightness: b,
      ),
      useMaterial3: true,
    );
    return MaterialApp(
      title: 'Smart Garden',
      debugShowCheckedModeBanner: false,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      home: _garden == null
          ? ConnectScreen(
              onConnected: _onConnected,
              enableBle: widget.enableBle,
            )
          : HomeScreen(garden: _garden!, onDisconnect: _disconnect),
    );
  }
}
