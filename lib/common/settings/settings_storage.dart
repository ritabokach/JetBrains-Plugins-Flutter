import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Настройки приложения, которые переживают перезапуск.
///
/// Обёртка над shared_preferences: ключи и формат значений знает только этот
/// класс. Cubit темы и Cubit языка получают его в конструкторе и про
/// shared_preferences не знают.
///
/// Хранилище читается один раз в `main`, до первого кадра. Дальше чтение
/// синхронное, из памяти, поэтому тема и язык не мигают при запуске.
final class SettingsStorage {
  SettingsStorage(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static const String _themeModeKey = 'theme_mode';
  static const String _localeKey = 'locale';

  /// Все ключи настроек. SharedPreferencesWithCache читает при старте только
  /// их.
  static const Set<String> keys = {_themeModeKey, _localeKey};

  /// Создаётся в `main` до `runApp`: чтение с диска асинхронное.
  static Future<SettingsStorage> create() async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(allowList: keys),
    );
    return SettingsStorage(prefs);
  }

  /// Сохранённая тема. Ничего не сохранено или сохранено то, чего мы не
  /// знаем: светлая.
  ThemeMode get themeMode => switch (_getString(_themeModeKey)) {
    'dark' => ThemeMode.dark,
    _ => ThemeMode.light,
  };

  Future<void> setThemeMode(ThemeMode mode) =>
      _setString(_themeModeKey, mode.name);

  /// Сохранённый язык. Ничего не сохранено: null, и язык берётся из системы.
  Locale? get locale => switch (_getString(_localeKey)) {
    'ru' => const Locale('ru'),
    'en' => const Locale('en'),
    _ => null,
  };

  /// В хранилище лежит только код языка: он же ключ локали в ARB.
  Future<void> setLocale(Locale locale) =>
      _setString(_localeKey, locale.languageCode);

  /// Чтение из кэша в памяти. Значение под ключом могла записать другая
  /// версия приложения другим типом: тогда getString бросит TypeError, а
  /// первый кадр из-за этого не должен падать. Нечитаемое считаем
  /// отсутствующим.
  String? _getString(String key) {
    try {
      return _prefs.getString(key);
    } on Object {
      return null;
    }
  }

  /// Запись настройки не обязана дойти до диска: если он недоступен, значение
  /// останется в памяти Cubit до перезапуска, но ошибка не всплывёт
  /// необработанным Future.
  Future<void> _setString(String key, String value) async {
    try {
      await _prefs.setString(key, value);
    } on Object {
      return;
    }
  }
}
