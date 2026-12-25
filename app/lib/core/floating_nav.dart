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

  static const _button = Size.square(52);

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown, // very small screens
    child: Material(
      color: context.colors.nav,
      elevation: 8,
      shadowColor: AppColors.navShadow,
      shape: const StadiumBorder(),
      child: Padding(
        padding: vertical
            ? const EdgeInsets.symmetric(vertical: 16, horizontal: 8)
            : const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
        child: Flex(
          direction: vertical ? Axis.vertical : Axis.horizontal,
          mainAxisSize: MainAxisSize.min,
          spacing: vertical ? 8 : 14,
          children: [
            _tab(context, 0, Icons.home_outlined, Icons.home, 'Início'),
            _tab(
              context,
              1,
              Icons.restaurant_rounded,
              Icons.restaurant_rounded,
              'Receitas',
            ),
            // An action, not a tab: plain, so it never looks like the current one.
            IconButton(
              onPressed: onCamera,
              tooltip: 'Tirar foto',
              style: IconButton.styleFrom(
                foregroundColor: context.colors.navMuted,
                fixedSize: _button,
              ),
              icon: const Icon(Icons.add_a_photo_outlined),
            ),
            _tab(
              context,
              2,
              Icons.person_outline_rounded,
              Icons.person_rounded,
              'Perfil',
            ),
          ],
        ),
      ),
    ),
  );

  Widget _tab(
    BuildContext context,
    int tab,
    IconData icon,
    IconData selectedIcon,
    String label,
  ) {
    final selected = tab == index;
    final colors = context.colors;
    return MergeSemantics(
      child: Semantics(
        selected: selected,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            IconButton(
              onPressed: () => onSelect(tab),
              tooltip: label,
              style: IconButton.styleFrom(
                foregroundColor: selected ? colors.navActive : colors.navMuted,
                fixedSize: _button,
              ),
              icon: Icon(selected ? selectedIcon : icon),
            ),
            if (selected)
              Container(
                width: 5,
                height: 5,
                margin: const EdgeInsets.only(bottom: 5),
                decoration: BoxDecoration(
                  color: colors.navActive,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
