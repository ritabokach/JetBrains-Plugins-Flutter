import 'package:flutter/material.dart';
import 'package:jetbrains_plugins/common/layout/breakpoints.dart';
import 'package:jetbrains_plugins/features/plugin/presentation/view/plugin_list_screen.dart';

/// Каркас вокруг списка и экрана маршрута.
///
/// Узкое окно: показывает только текущий экран, список и деталь сменяют друг
/// друга, как раньше. Широкое окно: список всегда слева, справа текущий экран
/// маршрута, то есть деталь, избранное, вендор или подсказка «выберите
/// плагин».
///
/// Список в широком окне живёт здесь, а не в маршруте, поэтому при смене
/// плагина он не пересоздаётся и прокрутка остаётся на месте.
class AdaptiveShell extends StatelessWidget {
  const AdaptiveShell({super.key, required this.child});

  /// Экран текущего маршрута внутри каркаса.
  final Widget child;

  static const double _listWidth = 420;

  @override
  Widget build(BuildContext context) {
    // Свой ScaffoldMessenger на экран маршрута: корневой показал бы SnackBar
    // сразу в обоих Scaffold'ах двухколоночного окна. В узком окне это
    // единственный экран, и сообщение по-прежнему видно.
    final content = ScaffoldMessenger(child: child);
    if (!Breakpoints.isExpanded(context)) return content;
    return Row(
      children: [
        const SizedBox(width: _listWidth, child: PluginListScreen()),
        const VerticalDivider(width: 1),
        Expanded(child: content),
      ],
    );
  }
}
