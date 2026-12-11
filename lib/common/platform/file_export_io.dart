import 'dart:io';

import 'package:flutter/services.dart';
import 'package:jetbrains_plugins/common/platform/export_result.dart';
import 'package:path_provider/path_provider.dart';

/// Android, iOS, desktop: файл ложится в папку загрузок, а если её у
/// платформы нет, в документы приложения.
///
/// На Android папка загрузок здесь своя у приложения
/// (`Android/data/<пакет>/files/Download`): общая папка загрузок требует
/// другого API. Путь показываем пользователю как есть.
///
/// На macOS папка загрузок закрыта песочницей без отдельного разрешения
/// (оно выдано в entitlements). Если запись туда всё же не прошла, файл
/// пробуем положить в документы приложения: лучше файл, чем ничего.
///
/// Наружу отсюда не вылетает ни одного исключения: экран обязан показать
/// пользователю сообщение о любой неудаче, поэтому все ошибки превращаются в
/// [ExportResult].
Future<ExportResult> exportTextFile(String fileName, String content) async {
  final Directory directory;
  try {
    directory =
        await getDownloadsDirectory() ??
        await getApplicationDocumentsDirectory();
  } on MissingPluginException {
    // У платформы нет реализации path_provider: писать некуда.
    return const NotSupported();
  } on UnsupportedError {
    return const NotSupported();
  } on PlatformException catch (error) {
    // Плагин ответил ошибкой: платформа путь умеет, но получить его не вышло.
    return ExportFailed('$error');
  } on Object catch (error) {
    return ExportFailed('$error');
  }
  final result = await _write(directory, fileName, content);
  if (result is! ExportFailed) return result;
  try {
    final documents = await getApplicationDocumentsDirectory();
    // Папка уже была та же: второй раз писать в неё бессмысленно.
    if (documents.path == directory.path) return result;
    return await _write(documents, fileName, content);
  } on MissingPluginException {
    return result;
  } on UnsupportedError {
    return result;
  } on Object {
    return result;
  }
}

/// Запись тоже не бросает: нет места, нет прав и ошибка плагина становятся
/// [ExportFailed] с текстом причины.
Future<ExportResult> _write(
  Directory directory,
  String fileName,
  String content,
) async {
  try {
    final file = File('${directory.path}${Platform.pathSeparator}$fileName');
    await file.writeAsString(content);
    return SavedTo(file.path);
  } on FileSystemException catch (error) {
    return ExportFailed(error.message);
  } on Object catch (error) {
    return ExportFailed('$error');
  }
}
