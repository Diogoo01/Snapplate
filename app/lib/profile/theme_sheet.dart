import 'package:material_ui/material_ui.dart';

import '../core/options_sheet.dart';

const themeLabels = {
  ThemeMode.system: 'Automático',
  ThemeMode.light: 'Claro',
  ThemeMode.dark: 'Escuro',
};

Future<ThemeMode?> showThemeSheet(BuildContext context, ThemeMode current) =>
    showOptionsSheet(
      context,
      title: 'Tema',
      selected: current,
      options: [
        for (final MapEntry(key: mode, value: label) in themeLabels.entries)
          (value: mode, label: label, icon: null),
      ],
    );
