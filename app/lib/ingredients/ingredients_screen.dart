import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/adaptive_page.dart';
import '../core/app_theme.dart';
import '../core/widgets.dart';
import 'ingredient.dart';
import 'ingredient_sheet.dart';
import 'ingredients_view_model.dart';

/// Pops with the confirmed ingredients, or null if the user goes back.
class IngredientsScreen extends StatelessWidget {
  const IngredientsScreen({super.key});

  Future<void> _edit(BuildContext context, int index) async {
    final model = context.read<IngredientsViewModel>();
    final edit = await showIngredientSheet(context, model.items[index]);
    if (edit == null || !context.mounted) return;
    final item = edit.item;
    item == null ? model.remove(index) : model.replace(index, item);
  }

  Future<void> _add(BuildContext context) async {
    final model = context.read<IngredientsViewModel>();
    final item = (await showIngredientSheet(context))?.item;
    if (item != null && context.mounted) model.add(item);
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<IngredientsViewModel>();
    final ready = model.status == LoadStatus.ready;
    return Scaffold(
      body: AdaptivePage(
        onBack: () => Navigator.pop(context),
        lead: _Lead(model: model),
        body: switch (model.status) {
          LoadStatus.loading => const LoadStateView.loading(
            'A procurar ingredientes…',
          ),
          LoadStatus.error => LoadStateView.error(
            'Não foi possível ler a foto. Verifica a ligação à internet.',
            onRetry: model.identify,
          ),
          LoadStatus.ready => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (model.items.isNotEmpty)
                AppCard(
                  padding: EdgeInsets.zero,
                  child: DividedColumn(
                    children: [
                      for (final (index, item) in model.items.indexed)
                        _IngredientRow(
                          item: item,
                          onTap: () => _edit(context, index),
                          onConfirm: () => model.confirm(index),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 4),
              TextButton.icon(
                onPressed: () => _add(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Adicionar'),
              ),
            ],
          ),
        },
        footer: ready
            ? FilledButton(
                onPressed: model.canContinue
                    ? () => Navigator.pop(context, model.items)
                    : null,
                child: const Text('Ver receitas'),
              )
            : null,
      ),
    );
  }
}

class _Lead extends StatelessWidget {
  const _Lead({required this.model});

  final IngredientsViewModel model;

  @override
  Widget build(BuildContext context) {
    final count = model.items.length;
    final pending = model.pendingCount;
    final (title, hint) = switch (model.status) {
      LoadStatus.loading => ('A ver a tua foto', 'Demora só uns segundos.'),
      LoadStatus.error => ('Algo correu mal', 'A tua foto não se perdeu.'),
      LoadStatus.ready when count == 0 => (
        'Sem ingredientes',
        'Adiciona pelo menos um para veres receitas.',
      ),
      LoadStatus.ready => (
        count == 1 ? '1 ingrediente' : '$count ingredientes',
        pending == 0
            ? 'Está tudo confirmado. Toca num para o corrigir.'
            : pending == 1
            ? 'Falta confirmar 1. Toca num para o corrigir.'
            : 'Falta confirmar $pending. Toca num para o corrigir.',
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: context.text.headlineMedium)),
            const SizedBox(width: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.memory(
                model.photo,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                semanticLabel: 'A tua foto',
                errorBuilder: (_, _, _) => const SizedBox.square(dimension: 56),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(hint, style: context.text.bodyMedium),
        const SampleDataNote(),
      ],
    );
  }
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow({
    required this.item,
    required this.onTap,
    required this.onConfirm,
  });

  final Ingredient item;
  final VoidCallback onTap;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        // Wraps instead of overflowing when the system text is large.
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            runAlignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              Text(item.name, style: context.text.bodyLarge),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                children: [
                  Text(item.quantityLabel, style: context.text.bodyMedium),
                  if (item.needsConfirmation)
                    FilledButton(
                      onPressed: onConfirm,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.onAccent,
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      child: Text(
                        'Confirmar',
                        semanticsLabel: 'Confirmar ${item.name}',
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
