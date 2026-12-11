import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:jetbrains_plugins/common/layout/breakpoints.dart';
import 'package:jetbrains_plugins/common/navigation/app_router.dart';

/// Открыть плагин по номеру. Так переходят карточки избранного и вендора.
///
/// Широкое окно: go. Маршрут вложен в «/», поэтому правая панель каркаса
/// просто меняет содержимое, а список слева остаётся на месте с той же
/// прокруткой. Узкое окно: push, чтобы «назад» вернул на тот экран, откуда
/// пришли: из избранного — в избранное, из вендора — в вендор.
void openPlugin(BuildContext context, int id) {
  final location = AppRoutes.plugin(id);
  if (Breakpoints.isExpanded(context)) {
    context.go(location);
  } else {
    context.push(location);
  }
}

/// Открыть страницу вендора. Правило то же, что у [openPlugin]: в широком
/// окне смена правой панели, в узком — новый экран в стеке с «назад» к
/// плагину.
void openVendor(BuildContext context, String slug) {
  final location = AppRoutes.vendor(slug);
  if (Breakpoints.isExpanded(context)) {
    context.go(location);
  } else {
    context.push(location);
  }
}
