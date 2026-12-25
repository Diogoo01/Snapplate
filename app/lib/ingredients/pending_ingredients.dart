import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/widgets.dart';
import 'ingredient.dart';

/// The ingredients the app is not sure about, why they are here and what to do.
class PendingIngredients extends StatefulWidget {
  const PendingIngredients({
    super.key,
    required this.items,
    required this.onCorrect,
    required this.onConfirm,
  });

  /// With the position of each one in the full list.
  final List<(int, Ingredient)> items;
  final ValueChanged<int> onCorrect;
  final ValueChanged<int> onConfirm;

  /// After confirming one, the next takes its place under the finger.
  static const pause = Duration(milliseconds: 400);

  @override
  State<PendingIngredients> createState() => _PendingIngredientsState();
}

class _PendingIngredientsState extends State<PendingIngredients> {
  Timer? _pause;

  /// A double tap must not confirm an ingredient that nobody looked at.
  void _confirm(int index) {
    if (_pause?.isActive ?? false) return;
    _pause = Timer(PendingIngredients.pause, () {});
    widget.onConfirm(index);
  }

  @override
  void dispose() {
    _pause?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final one = widget.items.length == 1;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: AppColors.accent, width: 2),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.help_outline_rounded,
                size: 20,
                color: colors.navActive,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  one
                      ? 'Confirma este ingrediente'
                      : 'Confirma estes ingredientes',
                  style: context.text.labelLarge?.copyWith(
                    color: colors.navActive,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            one
                ? 'Não o conseguimos ver bem na foto.'
                : 'Não os conseguimos ver bem na foto.',
            style: context.text.bodyMedium,
          ),
          DividedColumn(
            children: [
              for (final (index, item) in widget.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: _Pending(
                    item: item,
                    onCorrect: () => widget.onCorrect(index),
                    onConfirm: () => _confirm(index),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pending extends StatelessWidget {
  const _Pending({
    required this.item,
    required this.onCorrect,
    required this.onConfirm,
  });

  final Ingredient item;
  final VoidCallback onCorrect;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    const size = Size.fromHeight(48);
    final correct = OutlinedButton(
      onPressed: onCorrect,
      style: OutlinedButton.styleFrom(
        foregroundColor: context.colors.ink,
        side: BorderSide(color: context.colors.line, width: 1.5),
        minimumSize: size,
        shape: shape,
        textStyle: context.text.labelLarge,
      ),
      child: Text('Corrigir', semanticsLabel: 'Corrigir ${item.name}'),
    );
    final confirm = FilledButton(
      onPressed: onConfirm,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.onAccent,
        minimumSize: size,
        shape: shape,
      ),
      child: Text('Está certo', semanticsLabel: '${item.name} está certo'),
    );
    // Side by side, large words would break in the middle.
    final largeText = MediaQuery.textScalerOf(context).scale(16) > 21;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [
            Text(item.name, style: context.text.bodyLarge),
            Text(item.quantityLabel, style: context.text.bodyMedium),
          ],
        ),
        const SizedBox(height: 10),
        if (largeText) ...[
          confirm,
          const SizedBox(height: 8),
          correct,
        ] else
          Row(
            children: [
              Expanded(child: correct),
              const SizedBox(width: 10),
              Expanded(child: confirm),
            ],
          ),
      ],
    );
  }
}
