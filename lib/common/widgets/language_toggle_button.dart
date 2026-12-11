import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jetbrains_plugins/common/settings/locale_cubit.dart';
import 'package:jetbrains_plugins/l10n/app_localizations.dart';

/// Кнопка языка в шапке. Переключает русский и английский.
class LanguageToggleButton extends StatelessWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    // Язык берём из Localizations, а не из состояния Cubit: пока пользователь
    // ничего не выбрал, интерфейс идёт за системой, и Cubit об этом не знает.
    final code = Localizations.localeOf(context).languageCode;
    return IconButton(
      onPressed: () => context.read<LocaleCubit>().toggle(code),
      tooltip: AppLocalizations.of(context).actionToggleLanguage,
      icon: const Icon(Icons.translate),
    );
  }
}
