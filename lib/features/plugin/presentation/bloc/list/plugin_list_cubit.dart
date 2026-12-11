import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jetbrains_plugins/common/network/load_exception.dart';
import 'package:jetbrains_plugins/features/plugin/domain/i_plugin_repository.dart';
import 'package:jetbrains_plugins/features/plugin/domain/plugin_page_model.dart';
import 'package:jetbrains_plugins/features/plugin/presentation/bloc/list/plugin_list_state.dart';

class PluginListCubit extends Cubit<PluginListState> {
  PluginListCubit(this._repository) : super(const PluginListLoading());

  final IPluginRepository _repository;

  static const int _pageSize = 20;

  /// Пауза после последнего нажатия клавиши. Пока пользователь печатает,
  /// запросы в сеть не уходят: «kotlin» — это один запрос, а не шесть.
  static const Duration _searchDelay = Duration(milliseconds: 400);

  /// Таймер отложенного поиска. Каждая новая буква отменяет предыдущий,
  /// поэтому сработает только последний.
  Timer? _searchTimer;

  /// Немедленная загрузка: первый экран и кнопка «Повторить» не ждут паузы.
  /// Таймер поиска здесь намеренно не отменяется: если пользователь уже
  /// набрал новый запрос, после паузы выиграть должен он.
  Future<void> load() => _load(state.query);

  /// Ввод в поле поиска. Запрос уходит через [_searchDelay] после последнего
  /// нажатия, а не на каждую букву: предыдущий таймер отменяется.
  void search(String query) {
    _searchTimer?.cancel();
    _searchTimer = Timer(_searchDelay, () => _load(query.trim()));
  }

  Future<void> _load(String query) async {
    emit(PluginListLoading(query: query));
    final result = await _fetch(query);
    if (isClosed || state.query != query) return;
    emit(result);
  }

  /// Освобождает таймер: после закрытия Cubit не должен начинать загрузку.
  @override
  Future<void> close() {
    _searchTimer?.cancel();
    return super.close();
  }

  /// Экран вызывает метод, когда список докручен почти до конца, и может
  /// вызвать его несколько раз подряд. Лишние вызовы отсекаются здесь.
  Future<void> loadMore() async {
    final current = state;
    if (current is! PluginListLoaded ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }
    final loading = PluginListLoaded(
      query: current.query,
      items: current.items,
      hasMore: true,
      isLoadingMore: true,
      fromCache: current.fromCache,
    );
    emit(loading);
    try {
      // Смещение считаем по тому, что уже показано.
      final next = await _page(current.query, offset: current.items.length);
      // Пока ждали, могли начать новый поиск: тогда ответ уже не нужен.
      if (isClosed || state != loading) return;
      // Между запросами порядок на сервере может сдвинуться, тогда запись с
      // прошлой страницы придёт ещё раз. Повторы отбрасываем.
      final shown = {for (final plugin in current.items) plugin.id};
      emit(
        PluginListLoaded(
          query: current.query,
          items: [
            ...current.items,
            ...next.items.where((plugin) => !shown.contains(plugin.id)),
          ],
          hasMore: next.items.length == _pageSize,
          // Плашка остаётся, если хоть одна страница пришла из хранилища.
          fromCache: current.fromCache || next.fromCache,
        ),
      );
    } on LoadException catch (error) {
      if (isClosed || state != loading) return;
      emit(
        PluginListLoaded(
          query: current.query,
          items: current.items,
          hasMore: true,
          loadMoreError: error,
          fromCache: current.fromCache,
        ),
      );
    }
  }

  Future<PluginListState> _fetch(String query) async {
    try {
      final page = await _page(query, offset: 0);
      return PluginListLoaded(
        query: query,
        items: page.items,
        hasMore: page.items.length == _pageSize,
        fromCache: page.fromCache,
      );
    } on LoadException catch (error) {
      return PluginListFailure(query: query, error: error);
    }
  }

  Future<PluginPageModel> _page(String query, {required int offset}) async {
    final needle = query.trim();
    // У поиска кэша нет: без сети он покажет ошибку, как и раньше.
    if (needle.isEmpty) {
      return _repository.getPlugins(offset: offset, limit: _pageSize);
    }
    final found = await _repository.searchPlugins(
      needle,
      offset: offset,
      limit: _pageSize,
    );
    return PluginPageModel(items: found, fromCache: false);
  }
}
