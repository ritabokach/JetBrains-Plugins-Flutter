import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jetbrains_plugins/features/plugin/domain/plugin_model.dart';
import 'package:jetbrains_plugins/features/plugin/presentation/bloc/favorites/favorites_cubit.dart';
import 'package:jetbrains_plugins/l10n/app_localizations.dart';

/// Звезда в шапке детали: добавить плагин в избранное или убрать.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.plugin});

  final PluginModel plugin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // watch: кнопка перерисуется, когда изменится избранное.
    final selected = context.watch<FavoritesCubit>().contains(plugin.id);
    return IconButton(
      onPressed: () => context.read<FavoritesCubit>().toggle(plugin),
      tooltip: selected ? l10n.actionRemoveFavorite : l10n.actionAddFavorite,
      icon: Icon(selected ? Icons.star : Icons.star_border),
    );
  }
}
