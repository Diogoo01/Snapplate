import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/adaptive_page.dart';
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
    _startPause();
    widget.onConfirm(index);
  }

  void _startPause() {
    _pause?.cancel();
    _pause = Timer(PendingIngredients.pause, () {});
  }

  /// A photo that has just been read can move the buttons under the finger.
  @override
  void didUpdateWidget(PendingIngredients oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items.length > oldWidget.items.length) _startPause();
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
    final repeated = widget.items.first.$2.repeated;
    // Said once when it is the same for all, otherwise next to each one.
    final sameReason = widget.items.every((e) => e.$2.repeated == repeated);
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
          if (sameReason)
            Text(
              _reason(repeated: repeated, one: one),
              style: context.text.bodyMedium,
            ),
          DividedColumn(
            children: [
              for (final (index, item) in widget.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: _Pending(
                    item: item,
                    reason: sameReason
                        ? null
                        : _reason(repeated: item.repeated, one: true),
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

String _reason({required bool repeated, required bool one}) =>
    switch ((repeated, one)) {
      (true, true) => 'Apareceu em mais do que uma foto.',
      (true, false) => 'Apareceram em mais do que uma foto.',
      (false, true) => 'Não o conseguimos ver bem na foto.',
      (false, false) => 'Não os conseguimos ver bem na foto.',
    };

class _Pending extends StatelessWidget {
  const _Pending({
    required this.item,
    required this.reason,
    required this.onCorrect,
    required this.onConfirm,
  });

  final Ingredient item;
  final String? reason;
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
        if (reason case final reason?)
          Text(reason, style: context.text.bodyMedium),
        const SizedBox(height: 10),
        if (isLargeText(context)) ...[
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
