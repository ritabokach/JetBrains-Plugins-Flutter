import 'package:jetbrains_plugins/common/platform/export_result.dart';
import 'package:jetbrains_plugins/features/plugin/domain/plugin_model.dart';

/// Избранное. Хранится на устройстве и открывается без сети.
abstract interface class IFavoritesRepository {
  Future<List<PluginModel>> getAll();

  /// Сохраняет избранное целиком: хранилище «ключ → строка» пишет всё сразу.
  Future<void> saveAll(List<PluginModel> items);

  /// Отдаёт избранное файлом. Что получилось, зависит от платформы.
  Future<ExportResult> export(List<PluginModel> items);
}
