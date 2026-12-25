import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

/// Capsule that floats over the page: at the bottom in portrait, on the right
/// side in landscape, where height is scarce.
class FloatingNav extends StatelessWidget {
  const FloatingNav({
    super.key,
    required this.index,
    required this.onSelect,
    required this.onCamera,
    this.vertical = false,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onCamera;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface,
      shape: StadiumBorder(side: BorderSide(color: colors.line)),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Flex(
          direction: vertical ? Axis.vertical : Axis.horizontal,
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            _tab(context, 0, Icons.home_outlined, 'Início'),
            IconButton(
              onPressed: onCamera,
              tooltip: 'Tirar foto',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.onAccent,
                fixedSize: const Size.square(56),
              ),
              icon: const Icon(Icons.photo_camera_outlined),
            ),
            _tab(context, 1, Icons.restaurant_rounded, 'Receitas'),
          ],
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, int tab, IconData icon, String label) {
    final selected = tab == index;
    return Semantics(
      selected: selected,
      child: IconButton(
        onPressed: () => onSelect(tab),
        tooltip: label,
        style: IconButton.styleFrom(
          backgroundColor: selected ? context.colors.background : null,
          foregroundColor: selected ? context.colors.ink : context.colors.muted,
          fixedSize: const Size.square(48),
        ),
        icon: Icon(icon),
      ),
    );
  }
}
