import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 从 AnimeFlow 的 `lib/app/theme/theme_provider.dart` 取出的两个构建函数。
///
/// 原文件绑定了 Riverpod 与 Hive 的设置层，骨架阶段不需要那套状态管理，
/// 因此只搬「怎么造主题」这部分，保证观感与原项目完全一致。

const Color _lightBackground = Color(0xFFF2F3F5);

ThemeData buildLightTheme(Color seedColor) {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: _lightBackground,
    cardTheme: const CardThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
    ),
    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: Colors.white,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: _lightBackground,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
    ),
  );
}

ThemeData buildDarkTheme(Color seedColor) {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    ),
    appBarTheme: const AppBarTheme(
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
    ),
  );
}

/// 主题色候选，取自 AnimeFlow「设置 → 主题」的同一组色板
const List<({String name, Color color})> storeThemeColors = [
  (name: '默认蓝', color: Color(0xFF4C8DFF)),
  (name: '青碧', color: Color(0xFF12B5A5)),
  (name: '苔绿', color: Color(0xFF5B9E4A)),
  (name: '暖橙', color: Color(0xFFF08A3C)),
  (name: '绯红', color: Color(0xFFE3564E)),
  (name: '藤紫', color: Color(0xFF8A6BE0)),
];
