import 'package:flutter/material.dart';

import '../api.dart';

class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key});

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  final _pwd = TextEditingController(text: 'admin');
  bool _busy = false;
  String? _error;
  List<dynamic> _accounts = const [];
  int _usable = 0;
  String _realm = 'intl';

  @override
  void initState() {
    super.initState();
    if (WbApi.instance.panelToken != null) _load();
  }

  @override
  void dispose() {
    _pwd.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await WbApi.instance.login(_pwd.text);
      await _load();
    } catch (e) {
      setState(() => _error = '登录失败：$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _load() async {
    try {
      final r = await WbApi.instance.accounts(realm: _realm);
      if (!mounted) return;
      setState(() {
        _accounts = (r['accounts'] as List?) ?? const [];
        _usable = (r['usable'] as num?)?.toInt() ?? 0;
        _error = null;
      });
    } catch (e) {
      setState(() => _error = '加载失败：$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final loggedIn = WbApi.instance.panelToken != null;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: Text('账号',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ),
              if (loggedIn)
                IconButton(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh),
                  tooltip: '刷新',
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (!loggedIn)
            _card(scheme, [
              Text('需要面板密码才能读取账号池',
                  style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
              const SizedBox(height: 10),
              TextField(
                controller: _pwd,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: '面板密码',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: _busy ? null : _login,
                child: Text(_busy ? '登录中…' : '登录'),
              ),
            ])
          else ...[
            _card(scheme, [
              Row(
                children: [
                  Expanded(
                    child: Text('当前区域：$_realm',
                        style: const TextStyle(fontSize: 12)),
                  ),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'intl', label: Text('国际')),
                      ButtonSegment(value: 'cn', label: Text('国内')),
                    ],
                    selected: {_realm},
                    onSelectionChanged: (s) {
                      setState(() => _realm = s.first);
                      _load();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text('共 ${_accounts.length} 个 · 可用 $_usable',
                  style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
            ]),
            const SizedBox(height: 12),
            if (_accounts.isEmpty)
              _card(scheme, [
                Text('还没有账号',
                    style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
                const SizedBox(height: 6),
                Text('从原 WorkBuddyAPI 导出账号 JSON 后导入（导入功能待接入）',
                    style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
              ])
            else
              for (final a in _accounts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _accountRow(scheme, a),
                ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!,
                    style: TextStyle(fontSize: 12, color: scheme.error)),
              ),
          ],
        ],
      ),
    );
  }

  Widget _accountRow(ColorScheme scheme, dynamic a) {
    final map = a is Map ? a : <String, dynamic>{};
    final uid = map['uid']?.toString() ?? '-';
    final name = map['name']?.toString() ?? map['email']?.toString() ?? '';
    final enabled = map['enabled'] != false;
    final ready = map['ready'] == true;
    final credits = map['credits'];
    String creditText = '';
    if (credits is Map && credits['remain'] != null) {
      creditText = '积分 ${credits['remain']}';
    }
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor:
                  ready ? scheme.primaryContainer : scheme.surfaceContainerHighest,
              child: Text(uid.isEmpty ? '?' : uid.substring(0, 1).toUpperCase(),
                  style: const TextStyle(fontSize: 13)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.isEmpty ? uid : name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13),
                  ),
                  Text(
                    [if (credits != null) creditText, if (!enabled) '已停用']
                        .where((e) => e.isNotEmpty)
                        .join(' · '),
                    style: TextStyle(
                        fontSize: 11, color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Icon(ready ? Icons.check_circle : Icons.schedule,
                size: 18,
                color: ready ? scheme.primary : scheme.onSurfaceVariant),
          ],
        ),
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
            crossAxisAlignment: CrossAxisAlignment.start, children: children),
      ),
    );
  }
}
