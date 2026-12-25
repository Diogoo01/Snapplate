import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

/// The first letter of the name, or a person while there is no name.
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CircleAvatar(
      radius: size / 2,
      backgroundColor: context.colors.line,
      foregroundColor: context.colors.ink,
      child: name.isEmpty
          ? Icon(Icons.person_outline_rounded, size: size / 2)
          : Text(
              name.characters.first.toUpperCase(),
              textScaler: TextScaler.noScaling, // the circle does not grow
              style: context.text.titleMedium?.copyWith(fontSize: size * 0.38),
            ),
    ),
  );
}
