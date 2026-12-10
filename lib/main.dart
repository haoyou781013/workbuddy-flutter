import 'dart:async';

import 'package:flutter/material.dart';

import 'gateway.dart';

void main() {
  runApp(const WbApp());
}

class WbApp extends StatelessWidget {
  const WbApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WorkBuddy 网关',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0DBD8B)),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic> _status = const {};
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final s = await GatewayBridge.status();
      if (mounted) setState(() => _status = s);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final running = _status['running'] == true;
    final phase = _status['phase']?.toString() ?? '未知';
    final baseUrl = _status['baseUrl']?.toString() ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('WorkBuddy 网关')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: Icon(
                running ? Icons.check_circle : Icons.pause_circle,
                color: running ? scheme.primary : scheme.error,
              ),
              title: Text(running ? '网关运行中' : '网关未运行'),
              subtitle: Text('状态：$phase\n$baseUrl'),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () async {
              await GatewayBridge.start();
              await _refresh();
            },
            icon: const Icon(Icons.play_arrow),
            label: const Text('启动网关'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              await GatewayBridge.stop();
              await _refresh();
            },
            icon: const Icon(Icons.stop),
            label: const Text('停止网关'),
          ),
        ],
      ),
    );
  }
}
