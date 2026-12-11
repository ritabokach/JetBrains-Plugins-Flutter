import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jetbrains_plugins/common/settings/settings_storage.dart';

/// Какой язык выбран: русский, английский или ни один.
///
/// null значит «как в системе»: язык не выбирали, и MaterialApp берёт локаль
/// из настроек браузера или телефона. Выбор переживает перезапуск: он
/// записывается в [SettingsStorage].
class LocaleCubit extends Cubit<Locale?> {
  LocaleCubit(this._settings, {Locale? initial})
    : super(initial ?? _settings.locale);

  final SettingsStorage _settings;

  /// Переключает язык с текущего [currentLanguageCode] на другой.
  ///
  /// Код приходит от виджета из `Localizations.localeOf(context)`: там уже
  /// учтён системный язык, когда пользователь ещё ничего не выбирал.
  void toggle(String currentLanguageCode) {
    final next = currentLanguageCode == 'ru'
        ? const Locale('en')
        : const Locale('ru');
    emit(next);
    _settings.setLocale(next);
  }
}
