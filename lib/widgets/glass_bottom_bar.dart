import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

/// 悬浮玻璃底栏。
///
/// 按 AnimeFlow 的 `ShellBottomNavigation` 复刻：圆角 40 的胶囊、
/// 18px 背景模糊、0.78 透明度、滑动的高亮块（secondaryContainer）、
/// 图标 23px + labelSmall 文案。去掉了原版的头像槽位（商店用不到）。
class ShellBottomBar extends StatelessWidget {
  const ShellBottomBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    required this.position,
  });

  final List<({String label, IconData icon, IconData active})> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// 当前页面位置（连续值：1.0 = 第二页，1.5 = 正在往第二页滑一半）。
  ///
  /// 用连续值而不是索引，高亮块就能跟着页面滑动实时移动，
  /// 而不是点完才开始一段固定时长的动画。
  final ValueListenable<double> position;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final backgroundColor =
        NavigationBarTheme.of(context).backgroundColor ?? colors.surface;
    final labelSize = Theme.of(context).textTheme.labelSmall?.fontSize ?? 11;
    final height =
        math.max(64.0, 52 + MediaQuery.textScalerOf(context).scale(labelSize));
    final radius = BorderRadius.circular(40);

    return SafeArea(
      top: false,
      left: false,
      right: false,
      maintainBottomViewPadding: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow.withValues(alpha: 0.16),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    height: height,
                    decoration: BoxDecoration(
                      color: backgroundColor.withValues(alpha: 0.78),
                      borderRadius: radius,
                      border: Border.all(
                        color: colors.outlineVariant.withValues(alpha: 0.45),
                      ),
                    ),
                    padding: const EdgeInsets.all(5),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final itemWidth =
                            constraints.maxWidth / tabs.length;
                        return Stack(
                          children: [
                            ValueListenableBuilder<double>(
                              valueListenable: position,
                              builder: (context, pos, _) {
                                final clamped = pos.clamp(
                                    0.0, (tabs.length - 1).toDouble());
                                return PositionedDirectional(
                                  start: itemWidth * clamped,
                                  top: 0,
                                  bottom: 0,
                                  width: itemWidth,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: colors.secondaryContainer
                                          .withValues(alpha: 0.78),
                                      borderRadius:
                                          BorderRadius.circular(27),
                                    ),
                                  ),
                                );
                              },
                            ),
                            Row(
                              children: [
                                for (var i = 0; i < tabs.length; i++)
                                  Expanded(child: _destination(context, i)),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _destination(BuildContext context, int index) {
    final colors = Theme.of(context).colorScheme;

    // 选中态跟随高亮块的连续位置，而不是点击瞬间的 selectedIndex：
    // 间隔 ≥2 时旧逻辑会让被点的图标立刻变成选中态，而气泡还在移动，
    // 视觉上就是「图标先变、气泡后到」。现在要求气泡到达半格内才切换。
    return ValueListenableBuilder<double>(
      valueListenable: position,
      builder: (context, pos, _) {
        final selected = index == selectedIndex &&
            (pos - index).abs() < 0.5;
        final foreground =
            selected ? colors.onSecondaryContainer : colors.onSurfaceVariant;
        return _destinationBody(context, index, selected, foreground);
      },
    );
  }

  Widget _destinationBody(
      BuildContext context, int index, bool selected, Color foreground) {
    final tab = tabs[index];
    return Semantics(
      label: tab.label,
      button: true,
      selected: selected,
      onTap: () => onSelected(index),
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(27),
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            onTap: () => onSelected(index),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(selected ? tab.active : tab.icon,
                    size: 23, color: foreground),
                const SizedBox(height: 2),
                Text(
                  tab.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: foreground,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
