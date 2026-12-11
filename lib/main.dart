import 'package:flutter/material.dart';

import 'gateway.dart';
import 'pages/accounts_page.dart';
import 'pages/gateway_page.dart';
import 'pages/usage_page.dart';
import 'pages.dart';
import 'theme.dart';
import 'widgets/glass_bottom_bar.dart';

void main() => runApp(const WbApp());

class WbApp extends StatefulWidget {
  const WbApp({super.key});

  @override
  State<WbApp> createState() => _WbAppState();
}

class _WbAppState extends State<WbApp> {
  Color _seedColor = storeThemeColors.first.color;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WorkBuddy 网关',
      theme: buildLightTheme(_seedColor),
      darkTheme: buildDarkTheme(_seedColor),
      themeMode: ThemeMode.system,
      home: Shell(seedColor: _seedColor),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key, required this.seedColor});

  final Color seedColor;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  static const _switchDuration = Duration(milliseconds: 360);
  static const _switchCurve = Curves.easeInOutCubic;
  static const _tabs = [
    (label: '总览', icon: Icons.dashboard_outlined, active: Icons.dashboard),
    (label: '账号', icon: Icons.people_outline, active: Icons.people),
    (label: '密钥', icon: Icons.key_outlined, active: Icons.key),
    (label: '用量', icon: Icons.insights_outlined, active: Icons.insights),
    (label: '设置', icon: Icons.settings_outlined, active: Icons.settings),
  ];

  int _index = 0;
  late final PageController _pageController =
      PageController(initialPage: _index);
  final ValueNotifier<double> _pagePosition = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _pageController.addListener(_syncPagePosition);
    // 打开即拉起网关：前台服务已在运行时会直接返回
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final s = await GatewayBridge.status();
        // 用户手动停止过就不自动拉起；点「启动网关」会清掉这个标志
        if (s['manuallyStopped'] != true &&
            s['running'] != true &&
            s['starting'] != true) {
          await GatewayBridge.start();
        }
      } catch (_) {
        // 桥接不可用时静默，页面上的按钮仍可手动重试
      }
    });
  }

  @override
  void dispose() {
    _pageController.removeListener(_syncPagePosition);
    _pageController.dispose();
    _pagePosition.dispose();
    super.dispose();
  }

  void _syncPagePosition() {
    final p = _pageController.page;
    if (p != null && _pagePosition.value != p) _pagePosition.value = p;
  }

  void _select(int i) {
    if (i == _index) return;
    setState(() => _index = i);
    _pageController.animateToPage(i,
        duration: _switchDuration, curve: _switchCurve);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (i) => setState(() => _index = i),
        children: const [
          GatewayPage(),
          AccountsPage(),
          PlaceholderPage(title: '密钥', icon: Icons.key),
          UsagePage(),
          PlaceholderPage(title: '设置', icon: Icons.settings),
        ],
      ),
      extendBody: true,
      bottomNavigationBar: ShellBottomBar(
        tabs: _tabs,
        selectedIndex: _index,
        onSelected: _select,
        position: _pagePosition,
      ),
    );
  }
}
