import 'package:jetbrains_plugins/features/plugin/data/dto/stored_plugin_dto.dart';

/// Что приложение хранит у себя на диске: страницы списка, деталь плагина и
/// избранное.
///
/// Рядом с сетевым датасорсом. Репозиторий решает, откуда брать данные: сеть
/// есть — из сети, и сразу сохраняет сюда; сети нет — отсюда. Никаких
/// запросов в сеть здесь нет.
abstract interface class ILocalPluginDataSource {
  /// Сохранённая страница списка. Ничего не сохранено или сохранённое не
  /// читается: null.
  Future<List<StoredPluginDto>?> getPage({
    required int offset,
    required int limit,
  });

  /// Сохраняет страницу целиком под ключом из [offset] и [limit].
  Future<void> savePage({
    required int offset,
    required int limit,
    required List<StoredPluginDto> items,
  });

  /// Избранное. Ничего не сохранено или сохранённое не читается: пустой
  /// список.
  Future<List<StoredPluginDto>> getFavorites();

  Future<void> saveFavorites(List<StoredPluginDto> items);

  /// Сохранённая деталь плагина: нужна, чтобы открыть её без сети.
  Future<StoredPluginDto?> getPlugin(int id);

  Future<void> savePlugin(StoredPluginDto item);
}
