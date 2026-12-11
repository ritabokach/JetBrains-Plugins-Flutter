import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jetbrains_plugins/common/platform/export_result.dart';
import 'package:jetbrains_plugins/features/plugin/domain/i_favorites_repository.dart';
import 'package:jetbrains_plugins/features/plugin/domain/plugin_model.dart';

/// Избранное. Состояние — сами плагины, целиком: экран избранного рисует их
/// без сети.
///
/// Cubit создаётся в корне: звезда на детали и экран избранного смотрят в
/// одно и то же состояние.
class FavoritesCubit extends Cubit<List<PluginModel>> {
  FavoritesCubit(this._repository) : super(const []);

  final IFavoritesRepository _repository;

  /// Избранное меняли, пока с диска ещё читалось сохранённое. Поздний ответ
  /// [load] не должен затереть действие пользователя.
  bool _changed = false;

  /// Читает избранное с диска. Вызывается при запуске приложения.
  Future<void> load() async {
    final List<PluginModel> items;
    try {
      items = await _repository.getAll();
    } on Object {
      // Хранилище не читается: оставляем то, что уже показано, вместо
      // падения при запуске.
      return;
    }
    if (isClosed || _changed) return;
    emit(items);
  }

  bool contains(int id) => state.any((item) => item.id == id);

  /// Звезда на детали: добавить или убрать плагин. В избранное кладётся
  /// плагин целиком, а не номер: без сети его больше неоткуда взять.
  Future<void> toggle(PluginModel plugin) async {
    final previous = state;
    final next = contains(plugin.id)
        ? [
            for (final item in state)
              if (item.id != plugin.id) item,
          ]
        : [...state, plugin];
    // Экран обновляем сразу, запись на диск идёт следом.
    emit(next);
    _changed = true;
    try {
      await _repository.saveAll(next);
    } on Object {
      // Диск не принял запись: возвращаем экран к прежнему списку, чтобы
      // показанное и сохранённое не расходились молча.
      if (!isClosed) emit(previous);
    }
  }

  /// Кнопка «Экспортировать». Результат одноразовый, его показывает
  /// SnackBar, поэтому он возвращается экрану, а не кладётся в состояние.
  Future<ExportResult> export() => _repository.export(state);
}
