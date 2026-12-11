import 'package:flutter/material.dart';

import '../api.dart';

/// 用量页：参考原 WorkBuddy「用量」页的指标卡布局，
/// 数据来自网关 /usage（面板 token）。
class UsagePage extends StatefulWidget {
  const UsagePage({super.key});

  @override
  State<UsagePage> createState() => _UsagePageState();
}

class _UsagePageState extends State<UsagePage> {
  static const _ranges = [
    (key: 'today', label: '今日'),
    (key: '3d', label: '近 3 日'),
    (key: 'week', label: '本周'),
    (key: 'month', label: '本月'),
    (key: '30d', label: '近 30 天'),
    (key: 'all', label: '全部'),
  ];

  String _range = 'today';
  Map<String, dynamic> _usage = const {};
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (WbApi.instance.panelToken == null) {
      try {
        await WbApi.instance.login('admin');
      } catch (e) {
        if (mounted) setState(() => _error = '未登录面板：$e');
      }
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final r = await WbApi.instance.usage(_range);
      if (!mounted) return;
      setState(() => _usage = r);
    } catch (e) {
      if (mounted) setState(() => _error = '加载失败：$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  num _n(String k) => (_usage[k] as num?) ?? 0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final requests = _n('requests').toInt();
    final errors = _n('errors').toInt();
    final prompt = _n('prompt_tokens');
    final completion = _n('completion_tokens');
    final reasoning = _n('reasoning_tokens');
    final cached = _n('cached_tokens');
    final total = _n('total_tokens');
    final credit = _n('credit');
    final costCny = _n('cost_cny');
    final genMs = _n('gen_ms_sum');
    final genSamples = _n('gen_samples');
    final wallMs = _n('wall_ms_sum');
    final ttftMs = _n('ttft_ms_sum');
    final ttftSamples = _n('ttft_samples');
    final successRate = requests == 0
        ? 0.0
        : (requests - errors) / requests * 100;
    final speed = genSamples > 0 && genMs > 0
        ? completion / (genMs / 1000.0)
        : 0.0;
    final cacheRate = prompt > 0 ? cached / prompt * 100 : 0.0;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: Text('用量',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ),
              IconButton(
                onPressed: _busy ? null : _load,
                icon: const Icon(Icons.refresh),
                tooltip: '刷新',
              ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final r in _ranges)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(r.label),
                      selected: _range == r.key,
                      onSelected: (_) {
                        setState(() => _range = r.key);
                        _load();
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (_error != null)
            Text(_error!,
                style: TextStyle(fontSize: 12, color: scheme.error)),
          _metric(
            scheme,
            icon: Icons.toll_outlined,
            title: 'TOKEN 消耗',
            value: _fmt(total),
            lines: [
              '输入 ${_fmt(prompt)}',
              '输出 ${_fmt(completion)}',
              '思考 ${_fmt(reasoning)}',
              '缓存 ${_fmt(cached)}',
            ],
          ),
          _metric(
            scheme,
            icon: Icons.insights,
            title: '请求数',
            value: '$requests',
            unit: '次',
            lines: ['失败 $errors', '成功率 ${successRate.toStringAsFixed(1)}%'],
          ),
          _metric(
            scheme,
            icon: Icons.bolt,
            title: '生成速度',
            value: speed.toStringAsFixed(1),
            unit: 'tok/s',
            lines: [
              '平均耗时 ${_ms(wallMs, requests)}',
              '首字 ${_ms(ttftMs, ttftSamples)}',
            ],
          ),
          _metric(
            scheme,
            icon: Icons.cached,
            title: '缓存命中率',
            value: '${cacheRate.toStringAsFixed(1)}%',
            lines: ['缓存复用 ${_fmt(cached)} tokens'],
          ),
          _metric(
            scheme,
            icon: Icons.paid_outlined,
            title: '积分消耗',
            value: credit.toStringAsFixed(0),
            lines: ['折合 ¥${costCny.toStringAsFixed(2)}'],
          ),
          _metric(
            scheme,
            icon: Icons.check_circle_outline,
            title: '请求成功率',
            value: '${successRate.toStringAsFixed(1)}%',
            lines: ['$requests 次 · 失败 $errors 次'],
          ),
        ],
      ),
    );
  }

  String _fmt(num v) {
    if (v >= 1e9) return '${(v / 1e9).toStringAsFixed(2)}B';
    if (v >= 1e6) return '${(v / 1e6).toStringAsFixed(1)}M';
    if (v >= 1e3) return '${(v / 1e3).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }

  String _ms(num sum, num samples) {
    if (samples <= 0) return '-';
    return '${(sum / samples / 1000).toStringAsFixed(2)} s';
  }

  Widget _metric(
    ColorScheme scheme, {
    required IconData icon,
    required String title,
    required String value,
    String? unit,
    required List<String> lines,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 16, color: scheme.primary),
                  const SizedBox(width: 6),
                  Text(title,
                      style: TextStyle(
                          fontSize: 12, color: scheme.onSurfaceVariant)),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(value,
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w700)),
                  if (unit != null) ...[
                    const SizedBox(width: 4),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(unit,
                          style: TextStyle(
                              fontSize: 11, color: scheme.onSurfaceVariant)),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(lines.join(' · '),
                  style: TextStyle(
                      fontSize: 11, color: scheme.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }
}
