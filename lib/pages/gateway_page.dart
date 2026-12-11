import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api.dart';
import '../gateway.dart';

class GatewayPage extends StatefulWidget {
  const GatewayPage({super.key});

  @override
  State<GatewayPage> createState() => _GatewayPageState();
}

class _GatewayPageState extends State<GatewayPage> {
  Map<String, dynamic> _status = const {};
  Map<String, dynamic> _health = const {};
  String? _error;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final s = await GatewayBridge.status();
      Map<String, dynamic> h = const {};
      if (s['running'] == true) {
        try {
          h = await WbApi.instance.health();
        } catch (e) {
          _error = '健康检查失败：$e';
        }
      }
      if (!mounted) return;
      setState(() {
        _status = s;
        _health = h;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _start() async {
    await GatewayBridge.start();
    await _refresh();
  }

  Future<void> _stop() async {
    await GatewayBridge.stop();
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final running = _status['running'] == true;
    final phase = _status['phase']?.toString() ?? '未知';
    final baseUrl = _status['baseUrl']?.toString() ?? WbApi.instance.baseUrl;
    final port = _status['port']?.toString() ?? '8888';
    final lan = _status['lan'] == true;
    final accounts = _health['accounts']?.toString() ?? '-';
    final ready = _health['accounts_ready']?.toString() ?? '-';
    final realm = _health['realm']?.toString() ?? '-';

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Text('总览',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          _card(scheme, [
            Row(
              children: [
                // 聊天室设置页账号行同款：左圆头像（运行中显示对勾），
                // 右侧主状态 + 监听地址小字
                CircleAvatar(
                  radius: 22,
                  backgroundColor: running
                      ? scheme.primaryContainer
                      : scheme.surfaceContainerHighest,
                  child: Icon(
                    running ? Icons.check : Icons.pause,
                    size: 24,
                    color: running ? scheme.primary : scheme.error,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(running ? '运行中' : '未运行',
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text('监听 $baseUrl',
                          style: TextStyle(
                              fontSize: 11,
                              color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _kv(scheme, '状态', phase),
            _kv(scheme, '端口', port),
            _kv(scheme, '局域网', lan ? '已开启' : '仅本机'),
            _kv(scheme, '账号', '$accounts（可用 $ready）'),
            _kv(scheme, '区域', realm),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!,
                  style: TextStyle(fontSize: 12, color: scheme.error)),
            ],
          ]),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: running ? _stop : _start,
                  icon: Icon(running ? Icons.stop : Icons.play_arrow),
                  label: Text(running ? '停止网关' : '启动网关'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: baseUrl));
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('地址已复制')),
                  );
                },
                icon: const Icon(Icons.copy),
                tooltip: '复制地址',
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: _refresh,
                icon: const Icon(Icons.refresh),
                tooltip: '刷新',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _card(ColorScheme scheme, List<Widget> children) {
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }

  Widget _kv(ColorScheme scheme, String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 64,
            child: Text(k,
                style:
                    TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
          ),
          Expanded(
            child: Text(v,
                style: const TextStyle(fontSize: 12),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
