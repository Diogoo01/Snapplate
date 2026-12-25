import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/widgets.dart';

const themeLabels = {
  ThemeMode.system: 'Automático',
  ThemeMode.light: 'Claro',
  ThemeMode.dark: 'Escuro',
};

Future<ThemeMode?> showThemeSheet(
  BuildContext context,
  ThemeMode current,
) => showModalBottomSheet<ThemeMode>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      0,
      24,
      0,
      16 + MediaQuery.paddingOf(context).bottom,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text('Tema', style: context.text.titleMedium),
        ),
        DividedColumn(
          indent: 20,
          children: [
            for (final MapEntry(key: mode, value: label) in themeLabels.entries)
              MergeSemantics(
                child: Semantics(
                  selected: mode == current,
                  button: true,
                  child: InkWell(
                    onTap: () => Navigator.pop(context, mode),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(label, style: context.text.bodyLarge),
                          ),
                          if (mode == current)
                            Icon(
                              Icons.check_rounded,
                              color: context.colors.navActive,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  ),
);
