import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'widgets.dart';

/// A short list to choose from. Null when it is closed without a choice.
Future<T?> showOptionsSheet<T>(
  BuildContext context, {
  required String title,
  required List<({T value, String label, IconData? icon})> options,
  T? selected,
}) => showModalBottomSheet<T>(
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
          child: Text(title, style: context.text.titleMedium),
        ),
        DividedColumn(
          indent: 20,
          children: [
            for (final option in options)
              MergeSemantics(
                child: Semantics(
                  selected: selected == null ? null : option.value == selected,
                  button: true,
                  child: InkWell(
                    onTap: () => Navigator.pop(context, option.value),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          if (option.icon case final icon?) ...[
                            Icon(icon, size: 22),
                            const SizedBox(width: 14),
                          ],
                          Expanded(
                            child: Text(
                              option.label,
                              style: context.text.bodyLarge,
                            ),
                          ),
                          if (selected != null && option.value == selected)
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
