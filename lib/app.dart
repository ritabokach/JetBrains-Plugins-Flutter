import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jetbrains_plugins/common/navigation/app_router.dart';
import 'package:jetbrains_plugins/common/network/dio_client.dart';
import 'package:jetbrains_plugins/common/settings/locale_cubit.dart';
import 'package:jetbrains_plugins/common/settings/settings_storage.dart';
import 'package:jetbrains_plugins/common/theme/app_theme.dart';
import 'package:jetbrains_plugins/common/theme/theme_cubit.dart';
import 'package:jetbrains_plugins/features/plugin/data/api/plugin_api.dart';
import 'package:jetbrains_plugins/features/plugin/data/data_sources/local_plugin_data_source.dart';
import 'package:jetbrains_plugins/features/plugin/data/data_sources/network_plugin_data_source.dart';
import 'package:jetbrains_plugins/features/plugin/data/favorites_repository.dart';
import 'package:jetbrains_plugins/features/plugin/data/plugin_repository.dart';
import 'package:jetbrains_plugins/features/plugin/domain/i_favorites_repository.dart';
import 'package:jetbrains_plugins/features/plugin/domain/i_plugin_repository.dart';
import 'package:jetbrains_plugins/features/plugin/presentation/bloc/favorites/favorites_cubit.dart';
import 'package:jetbrains_plugins/features/plugin/presentation/bloc/list/plugin_list_cubit.dart';
import 'package:jetbrains_plugins/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Корень приложения. Его запускают все таргеты: web, desktop, Android.
///
/// Здесь собираются зависимости. Только app.dart знает, какая реализация
/// стоит за [IPluginRepository] и [IFavoritesRepository]. Остальные получают
/// их через `context.read`.
///
/// [settings] прочитаны в `main` до первого кадра: тема и язык не мигают при
/// запуске. [locale], если задан, перекрывает сохранённый язык; иначе язык
/// берётся из настроек пользователя или из системы.
class App extends StatelessWidget {
  const App({super.key, required this.settings, this.locale});

  final SettingsStorage settings;
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    // Один локальный датасорс на всё приложение: его делят кэш списка, кэш
    // детали и избранное.
    final local = LocalPluginDataSource(SharedPreferencesAsync());
    return MultiRepositoryProvider(
      providers: [
        // Цепочка собирается только здесь: Dio → API-клиент → датасорс →
        // репозиторий. Dio один на всё приложение. Локальный датасорс —
        // второй источник того же репозитория.
        RepositoryProvider<IPluginRepository>(
          create: (_) => PluginRepository(
            NetworkPluginDataSource(PluginApi(DioClient.create())),
            local,
          ),
        ),
        RepositoryProvider<IFavoritesRepository>(
          create: (_) => FavoritesRepository(local),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                PluginListCubit(context.read<IPluginRepository>())..load(),
          ),
          // Избранное нужно и детали, и своему экрану, поэтому оно в корне.
          BlocProvider(
            create: (context) =>
                FavoritesCubit(context.read<IFavoritesRepository>())..load(),
          ),
          // Тема и язык относятся ко всему приложению, поэтому их Cubit тоже
          // здесь.
          BlocProvider(create: (_) => ThemeCubit(settings)),
          BlocProvider(create: (_) => LocaleCubit(settings, initial: locale)),
        ],
        // BlocBuilder пересобирает MaterialApp, когда меняются язык или тема.
        child: BlocBuilder<LocaleCubit, Locale?>(
          builder: (context, appLocale) => BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) => MaterialApp.router(
              routerConfig: AppRouter.router,
              // Заголовок вкладки браузера тоже подпись, поэтому он из ARB.
              onGenerateTitle: (context) =>
                  AppLocalizations.of(context).appTitle,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              locale: appLocale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        ),
      ),
    );
  }
}
