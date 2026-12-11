import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jetbrains_plugins/common/layout/adaptive_shell.dart';
import 'package:jetbrains_plugins/common/widgets/app_scaffold.dart';
import 'package:jetbrains_plugins/common/widgets/message_view.dart';
import 'package:jetbrains_plugins/features/plugin/presentation/view/favorites_screen.dart';
import 'package:jetbrains_plugins/features/plugin/presentation/view/plugin_detail_screen.dart';
import 'package:jetbrains_plugins/features/plugin/presentation/view/plugin_home_screen.dart';
import 'package:jetbrains_plugins/features/plugin/presentation/view/vendor_screen.dart';
import 'package:jetbrains_plugins/l10n/app_localizations.dart';

abstract final class AppRoutes {
  static const String list = '/';
  static const String favorites = '/favorites';

  static String plugin(int id) => '/plugin/$id';

  static String vendor(String slug) => '/vendor/${Uri.encodeComponent(slug)}';
}

abstract final class AppRouter {
  static const Duration _transition = Duration(milliseconds: 300);

  static final GoRouter router = _create();

  static GoRouter _create() {
    GoRouter.optionURLReflectsImperativeAPIs = true;
    return GoRouter(
      initialLocation: AppRoutes.list,
      routes: [
        // Каркас: в широком окне список слева, экран маршрута справа, в узком
        // только экран маршрута. Сами маршруты от ширины не зависят.
        ShellRoute(
          builder: (context, state, child) => AdaptiveShell(child: child),
          routes: [
            GoRoute(
              path: AppRoutes.list,
              pageBuilder: (context, state) =>
                  _page(state, const PluginHomeScreen()),
              routes: [
                // Избранное внутри каркаса: в широком окне оно справа от
                // списка, в узком — отдельный экран со стрелкой «назад».
                GoRoute(
                  path: 'favorites',
                  pageBuilder: (context, state) =>
                      _page(state, const FavoritesScreen()),
                ),
                // Вложенный маршрут: если открыть /plugin/3 по ссылке, под
                // деталью всё равно лежит список, и стрелка «назад» есть.
                GoRoute(
                  path: 'plugin/:id',
                  pageBuilder: (context, state) => _page(
                    state,
                    _withId(
                      state,
                      // Ключ по номеру обязателен: в широком окне go с
                      // /plugin/1 на /plugin/5 переиспользует ту же страницу,
                      // и без ключа Bloc детали остался бы от прошлого плагина.
                      (id) => PluginDetailScreen(key: ValueKey(id), id: id),
                    ),
                  ),
                ),
                GoRoute(
                  path: 'vendor/:slug',
                  pageBuilder: (context, state) {
                    final slug = state.pathParameters['slug'] ?? '';
                    // Тот же ключ по slug: переход с вендора на другого
                    // вендора не должен оставить старый Bloc.
                    return _page(
                      state,
                      VendorScreen(key: ValueKey(slug), slug: slug),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ],
      errorBuilder: (context, state) => const _NotFoundScreen(),
    );
  }

  static Widget _withId(GoRouterState state, Widget Function(int id) build) {
    final id = int.tryParse(state.pathParameters['id'] ?? '');
    return id == null ? const _NotFoundScreen() : build(id);
  }

  static Page<void> _page(GoRouterState state, Widget child) {
    return CustomTransitionPage(
      key: state.pageKey,
      transitionDuration: _transition,
      reverseTransitionDuration: _transition,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final incoming = animation.drive(
          CurveTween(curve: Curves.easeOutCubic),
        );
        final outgoing = secondaryAnimation.drive(
          CurveTween(curve: Curves.easeOutCubic),
        );
        return SlideTransition(
          position: Tween(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(incoming),
          child: SlideTransition(
            position: Tween(
              begin: Offset.zero,
              end: const Offset(-0.25, 0),
            ).animate(outgoing),
            child: FadeTransition(opacity: incoming, child: child),
          ),
        );
      },
    );
  }
}

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: MessageView(text: AppLocalizations.of(context).pageNotFound),
    );
  }
}
