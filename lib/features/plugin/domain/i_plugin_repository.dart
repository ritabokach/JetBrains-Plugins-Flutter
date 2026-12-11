import 'package:jetbrains_plugins/features/plugin/domain/plugin_model.dart';
import 'package:jetbrains_plugins/features/plugin/domain/plugin_page_model.dart';
import 'package:jetbrains_plugins/features/plugin/domain/vendor_model.dart';

/// Откуда берутся данные каталога.
///
/// Cubit и Bloc знают только этот интерфейс, реализация лежит в data. Все
/// методы при ошибке бросают LoadException из `common/network`.
abstract interface class IPluginRepository {
  /// Страница каталога: [limit] записей, начиная с [offset]. Без сети отдаёт
  /// сохранённую страницу, если она есть.
  Future<PluginPageModel> getPlugins({required int offset, required int limit});

  /// Плагины, в названии или описании которых есть [query]. Поиск в сеть идёт
  /// как есть, кэша у него нет.
  Future<List<PluginModel>> searchPlugins(
    String query, {
    required int offset,
    required int limit,
  });

  /// null, если плагина с таким номером нет. Без сети отдаёт сохранённую
  /// деталь, если она есть.
  Future<PluginModel?> getPlugin(int id);

  /// null, если вендора с таким ключом нет.
  Future<VendorModel?> getVendor(String slug);

  Future<List<PluginModel>> getPluginsByVendor(String slug);
}
