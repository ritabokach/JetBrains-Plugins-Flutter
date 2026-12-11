import 'package:jetbrains_plugins/features/plugin/domain/plugin_model.dart';

/// Страница списка плагинов и то, откуда она взялась.
final class PluginPageModel {
  const PluginPageModel({required this.items, required this.fromCache});

  final List<PluginModel> items;

  /// Сети не было, страница прочитана из локального хранилища. Экран
  /// показывает над списком плашку об этом.
  final bool fromCache;
}
