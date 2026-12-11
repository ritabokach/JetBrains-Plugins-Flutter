import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jetbrains_plugins/common/navigation/app_navigation.dart';
import 'package:jetbrains_plugins/common/platform/export_result.dart';
import 'package:jetbrains_plugins/common/widgets/app_scaffold.dart';
import 'package:jetbrains_plugins/common/widgets/content_width.dart';
import 'package:jetbrains_plugins/common/widgets/message_view.dart';
import 'package:jetbrains_plugins/features/plugin/domain/plugin_model.dart';
import 'package:jetbrains_plugins/features/plugin/presentation/bloc/favorites/favorites_cubit.dart';
import 'package:jetbrains_plugins/features/plugin/presentation/view/widgets/plugin_card.dart';
import 'package:jetbrains_plugins/l10n/app_localizations.dart';

/// Экран избранного. Плагины берутся из хранилища, сеть не нужна.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<FavoritesCubit, List<PluginModel>>(
      builder: (context, items) => AppScaffold(
        actions: [
          IconButton(
            // Экспортировать пустой список незачем.
            onPressed: items.isEmpty ? null : () => _export(context),
            tooltip: l10n.actionExportFavorites,
            icon: const Icon(Icons.file_download),
          ),
        ],
        body: items.isEmpty
            ? MessageView(text: l10n.favoritesEmpty)
            : ContentWidth(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final plugin = items[index];
                    return PluginCard(
                      plugin: plugin,
                      // В узком окне push: «назад» вернёт в избранное.
                      onTap: () => openPlugin(context, plugin.id),
                    );
                  },
                ),
              ),
      ),
    );
  }

  /// Результат показываем всегда, и неудачный тоже: молчать нельзя.
  Future<void> _export(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await _exportResult(context);
    final message = switch (result) {
      SavedTo(:final path) => l10n.exportSavedTo(path),
      Downloaded() => l10n.exportDownloaded,
      NotSupported() => l10n.exportNotSupported,
      ExportFailed(:final reason) => l10n.exportFailed(reason),
    };
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  /// Неожиданное исключение самого экспорта тоже должно дойти до экрана
  /// сообщением, а не потеряться в консоли.
  Future<ExportResult> _exportResult(BuildContext context) async {
    try {
      return await context.read<FavoritesCubit>().export();
    } on Object catch (error) {
      return ExportFailed('$error');
    }
  }
}
