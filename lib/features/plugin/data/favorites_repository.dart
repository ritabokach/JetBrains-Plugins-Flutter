import 'package:jetbrains_plugins/common/platform/file_export.dart';
import 'package:jetbrains_plugins/features/plugin/data/data_sources/i_local_plugin_data_source.dart';
import 'package:jetbrains_plugins/features/plugin/data/mappers/stored_plugin_mapper.dart';
import 'package:jetbrains_plugins/features/plugin/domain/i_favorites_repository.dart';
import 'package:jetbrains_plugins/features/plugin/domain/plugin_model.dart';

/// Избранное в локальном хранилище. Сети здесь нет вообще.
final class FavoritesRepository implements IFavoritesRepository {
  const FavoritesRepository(this._local);

  final ILocalPluginDataSource _local;

  @override
  Future<List<PluginModel>> getAll() async => [
    for (final item in await _local.getFavorites()) item.toModel(),
  ];

  @override
  Future<void> saveAll(List<PluginModel> items) =>
      _local.saveFavorites([for (final item in items) item.toStored()]);

  /// CSV: номер, название, вендор, загрузки, оценка, модель распространения,
  /// теги. Данные как в API, без перевода: файл читают таблицы, а не
  /// пользователь интерфейса.
  @override
  Future<ExportResult> export(List<PluginModel> items) {
    final lines = [
      _header,
      for (final item in items)
        [
          '${item.id}',
          item.name,
          item.vendor.name,
          '${item.downloads}',
          item.rating?.toString() ?? '',
          item.pricing.name,
          item.tags.join(_tagSeparator),
        ].map(_cell).join(','),
    ];
    return exportTextFile(_fileName, '${lines.join('\n')}\n');
  }

  static const String _header = 'id,name,vendor,downloads,rating,pricing,tags';

  /// Теги внутри одной ячейки: запятая разделила бы их на столбцы.
  static const String _tagSeparator = ';';

  static const String _fileName = 'jetbrains_plugins_favorites.csv';

  /// Ячейка CSV: запятая, кавычка и перевод строки внутри значения ломают
  /// разметку, поэтому такое значение берётся в кавычки, а кавычки внутри
  /// удваиваются. Правило из RFC 4180.
  static String _cell(String value) =>
      _needsQuotes.hasMatch(value) ? '"${value.replaceAll('"', '""')}"' : value;
}

final RegExp _needsQuotes = RegExp(r'[",\n\r]');
