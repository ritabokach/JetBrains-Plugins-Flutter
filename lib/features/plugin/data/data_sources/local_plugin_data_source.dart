import 'dart:convert';

import 'package:jetbrains_plugins/features/plugin/data/data_sources/i_local_plugin_data_source.dart';
import 'package:jetbrains_plugins/features/plugin/data/dto/stored_plugin_dto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Локальные данные в shared_preferences.
///
/// Хранилище «ключ → строка», поэтому список записей лежит под одним ключом
/// одной JSON-строкой: читаем целиком и пишем целиком. В браузере это
/// localStorage, его видно в F12 → Application → Local Storage.
///
/// Чтение защищено целиком: под ключом могло остаться значение другого типа
/// от старой версии приложения, JSON мог испортиться, плагин хранилища мог
/// ответить ошибкой. Любая такая запись считается отсутствующей: наверх
/// уходит null или пустой список, но не исключение.
final class LocalPluginDataSource implements ILocalPluginDataSource {
  LocalPluginDataSource(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const String _favoritesKey = 'favorites';

  static String _pageKey(int offset, int limit) => 'page_${offset}_$limit';

  static String _pluginKey(int id) => 'plugin_$id';

  @override
  Future<List<StoredPluginDto>?> getPage({
    required int offset,
    required int limit,
  }) => _readList(_pageKey(offset, limit));

  @override
  Future<void> savePage({
    required int offset,
    required int limit,
    required List<StoredPluginDto> items,
  }) => _writeList(_pageKey(offset, limit), items);

  @override
  Future<List<StoredPluginDto>> getFavorites() async =>
      await _readList(_favoritesKey) ?? [];

  @override
  Future<void> saveFavorites(List<StoredPluginDto> items) =>
      _writeList(_favoritesKey, items);

  @override
  Future<StoredPluginDto?> getPlugin(int id) async {
    try {
      final json = await _prefs.getString(_pluginKey(id));
      if (json == null) return null;
      return StoredPluginDto.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } on Object {
      // Чтение внутри try: getString бросает TypeError, если под ключом
      // лежит значение другого типа. Такую запись считаем отсутствующей.
      return null;
    }
  }

  @override
  Future<void> savePlugin(StoredPluginDto item) =>
      _prefs.setString(_pluginKey(item.id), jsonEncode(item.toJson()));

  Future<List<StoredPluginDto>?> _readList(String key) async {
    try {
      final json = await _prefs.getString(key);
      if (json == null) return null;
      final list = jsonDecode(json) as List<dynamic>;
      return [
        for (final item in list)
          StoredPluginDto.fromJson(item as Map<String, dynamic>),
      ];
    } on Object {
      // Битое значение, чужая версия формата или ошибка плагина: кэша нет.
      // Экран покажет ошибку сети, а не упадёт при запуске.
      return null;
    }
  }

  Future<void> _writeList(String key, List<StoredPluginDto> items) => _prefs
      .setString(key, jsonEncode([for (final item in items) item.toJson()]));
}
