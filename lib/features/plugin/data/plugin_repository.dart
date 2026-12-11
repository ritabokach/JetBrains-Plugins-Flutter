import 'dart:async';

import 'package:jetbrains_plugins/common/network/load_exception.dart';
import 'package:jetbrains_plugins/features/plugin/data/data_sources/i_local_plugin_data_source.dart';
import 'package:jetbrains_plugins/features/plugin/data/data_sources/i_plugin_data_source.dart';
import 'package:jetbrains_plugins/features/plugin/data/dto/plugin_dto.dart';
import 'package:jetbrains_plugins/features/plugin/data/dto/rating_dto.dart';
import 'package:jetbrains_plugins/features/plugin/data/mappers/plugin_mapper.dart';
import 'package:jetbrains_plugins/features/plugin/data/mappers/stored_plugin_mapper.dart';
import 'package:jetbrains_plugins/features/plugin/domain/i_plugin_repository.dart';
import 'package:jetbrains_plugins/features/plugin/domain/plugin_model.dart';
import 'package:jetbrains_plugins/features/plugin/domain/plugin_page_model.dart';
import 'package:jetbrains_plugins/features/plugin/domain/vendor_model.dart';

/// Репозиторий на двух датасорсах: сетевом и локальном.
///
/// Репозиторий берёт DTO у датасорсов и отдаёт наверх только модели
/// приложения. Где взять данные, решает он: Cubit про кэш не знает, он видит
/// только флаг [PluginPageModel.fromCache].
///
/// Каждая успешная страница и каждая успешная деталь сразу сохраняются на
/// диск. Кэш подставляется, только если сети нет или сервер не ответил по
/// таймауту. Ошибку сервера и 404 кэшем не прикрываем: сервер ответил, и
/// ответ надо показать. Ошибки датасорса уже переведены в LoadException и
/// идут наверх как есть, кроме 404 у детали и вендора: это не ошибка, а
/// «записи нет». Ошибка оценки деталь не роняет: оценка необязательна и
/// проглатывается, деталь откроется без неё.
final class PluginRepository implements IPluginRepository {
  PluginRepository(this._network, this._local);

  final IPluginDataSource _network;
  final ILocalPluginDataSource _local;

  @override
  Future<PluginPageModel> getPlugins({
    required int offset,
    required int limit,
  }) async {
    try {
      // Каталог открывается самыми популярными плагинами.
      final page = await _network.searchPlugins(
        orderBy: _byDownloads,
        offset: offset,
        max: limit,
      );
      final items = [for (final plugin in page.plugins) plugin.toModel()];
      // Сеть ответила: сохраняем каждую страницу отдельно, на случай когда
      // сети не будет. До конца списка можно и не долистать.
      await _cache(
        () => _local.savePage(
          offset: offset,
          limit: limit,
          items: [for (final item in items) item.toStored()],
        ),
      );
      return PluginPageModel(items: items, fromCache: false);
    } on LoadException catch (error) {
      // Кэш нужен, только когда сеть не ответила. Ошибку сервера и 404 им не
      // прикрываем: сервер ответил, и ответ надо показать.
      if (!_isNoNetwork(error)) rethrow;
      final cached = await _local.getPage(offset: offset, limit: limit);
      // Сохранённого нет: экран покажет ту же ошибку, что и без кэша.
      if (cached == null) rethrow;
      return PluginPageModel(
        items: [for (final item in cached) item.toModel()],
        fromCache: true,
      );
    }
  }

  @override
  Future<List<PluginModel>> searchPlugins(
    String query, {
    required int offset,
    required int limit,
  }) async {
    // Результаты поиска остаются в порядке релевантности: по `kot` первым
    // должен быть Kotlin. Кэша у поиска нет.
    final page = await _network.searchPlugins(
      search: query,
      offset: offset,
      max: limit,
    );
    return [for (final plugin in page.plugins) plugin.toModel()];
  }

  @override
  Future<PluginModel?> getPlugin(int id) async {
    try {
      final PluginDto plugin;
      final RatingDto? rating;
      try {
        // Оценки в ответе плагина нет, её отдаёт отдельный адрес. Запросы не
        // зависят друг от друга, поэтому идут параллельно. Оценка
        // необязательна: её ошибка не должна ронять деталь.
        (plugin, rating) = await (
          _network.getPlugin(id),
          _ratingOrNull(id),
        ).wait;
      } on ParallelWaitError<
        (PluginDto?, RatingDto?),
        (AsyncError?, AsyncError?)
      > catch (error) {
        // .wait у пары бросает не исходную ошибку, а ParallelWaitError с
        // ошибками обоих запросов. Ошибки /rating _ratingOrNull превращает в
        // null, а по контракту датасорса сбои приходят только как
        // LoadException, поэтому в $1 может быть лишь ошибка плагина.
        final first = error.errors.$1!;
        // 404 — не ошибка, а «такого плагина нет». Кэш здесь не нужен.
        if (first.error is NotFoundException) return null;
        // Дальше ошибку ловит внешний catch: если сети нет, он отдаст
        // сохранённую деталь.
        Error.throwWithStackTrace(first.error, first.stackTrace);
      }
      final model = plugin.toModel(rating: rating?.average);
      // Сеть ответила: сохраняем деталь целиком, чтобы открыть её без сети.
      await _cache(() => _local.savePlugin(model.toStored()));
      return model;
    } on LoadException catch (error) {
      if (!_isNoNetwork(error)) rethrow;
      final cached = await _local.getPlugin(id);
      if (cached == null) rethrow;
      return cached.toModel();
    }
  }

  /// Оценка необязательна: любая LoadException от `/rating` значит «оценки
  /// нет», а сам плагин при этом уже пришёл и показывается как обычно.
  Future<RatingDto?> _ratingOrNull(int id) async {
    try {
      return await _network.getRating(id);
    } on LoadException {
      return null;
    }
  }

  @override
  Future<VendorModel?> getVendor(String slug) async {
    try {
      final vendor = await _network.getVendor(slug);
      return vendor.toModel();
    } on NotFoundException {
      return null;
    }
  }

  @override
  Future<List<PluginModel>> getPluginsByVendor(String slug) async {
    final plugins = await _network.getVendorPlugins(slug);
    return [for (final plugin in plugins) plugin.toModel()];
  }

  /// Запись кэша — оптимизация, а не часть загрузки.
  ///
  /// Переполненное хранилище браузера, недоступный диск или ошибка плагина не
  /// должны прятать данные, которые уже пришли из сети. Поэтому ошибка записи
  /// гасится здесь и наверх не идёт.
  Future<void> _cache(Future<void> Function() write) async {
    try {
      await write();
    } on Object {
      // Сюда приходит любая ошибка хранилища: показывать её пользователю
      // нечего, данные у него уже есть.
      return;
    }
  }

  static const String _byDownloads = 'downloads';

  /// Отказ именно сети, а не ответ сервера: только тогда смотрим в кэш.
  static bool _isNoNetwork(LoadException error) =>
      error is NoConnectionException || error is TimeoutLoadException;
}
