import 'package:flutter/material.dart';
import 'package:jetbrains_plugins/common/layout/breakpoints.dart';
import 'package:jetbrains_plugins/features/plugin/presentation/view/plugin_list_screen.dart';
import 'package:jetbrains_plugins/l10n/app_localizations.dart';

/// Экран по адресу «/».
///
/// В узком окне это список. В широком список уже стоит слева в каркасе, а
/// справа, пока плагин не выбран, подсказка.
class PluginHomeScreen extends StatelessWidget {
  const PluginHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Breakpoints.isExpanded(context)) return const PluginListScreen();
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Text(
          AppLocalizations.of(context).selectPluginHint,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
