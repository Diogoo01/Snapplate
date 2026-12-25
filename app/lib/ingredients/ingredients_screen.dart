import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/adaptive_page.dart';
import '../core/app_theme.dart';
import '../core/options_sheet.dart';
import '../core/widgets.dart';
import '../photo/photo_service.dart';
import '../photo/photo_view_model.dart';
import 'ingredient.dart';
import 'ingredient_sheet.dart';
import 'ingredients_view_model.dart';
import 'pending_ingredients.dart';
import 'photo_strip.dart';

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

  Future<void> _addPhoto(BuildContext context) async {
    final model = context.read<IngredientsViewModel>();
    final photos = context.read<PhotoViewModel>();
    final source = await showOptionsSheet<PhotoSource>(
      context,
      title: 'Outra foto',
      options: const [
        (
          value: PhotoSource.camera,
          label: 'Tirar foto',
          icon: Icons.photo_camera_outlined,
        ),
        (
          value: PhotoSource.gallery,
          label: 'Escolher da galeria',
          icon: Icons.photo_library_outlined,
        ),
      ],
    );
    if (source == null) return;
    final photo = await photos.pick(source);
    if (photo != null) {
      await model.addPhoto(photo);
    } else {
      model.reportPickError(photos.takeError());
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<IngredientsViewModel>();
    final ready = model.status == LoadStatus.ready;
    final pending = model.pending;
    final settled = model.settled;
    return Scaffold(
      body: AdaptivePage(
        onBack: () => Navigator.pop(context),
        lead: _Lead(model: model, onAddPhoto: () => _addPhoto(context)),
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
              if (pending.isNotEmpty) ...[
                PendingIngredients(
                  items: pending,
                  onCorrect: (index) => _edit(context, index),
                  onConfirm: model.confirm,
                ),
                const SizedBox(height: 14),
              ],
              if (settled.isNotEmpty)
                AppCard(
                  padding: EdgeInsets.zero,
                  child: DividedColumn(
                    children: [
                      for (final (index, item) in settled)
                        _IngredientRow(
                          item: item,
                          onTap: () => _edit(context, index),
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
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (pending.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        pending.length == 1
                            ? 'Falta 1 por rever'
                            : 'Faltam ${pending.length} por rever',
                        style: context.text.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  FilledButton(
                    onPressed: model.canContinue
                        ? () => Navigator.pop(context, model.items)
                        : null,
                    child: const Text('Ver receitas'),
                  ),
                ],
              )
            : null,
      ),
    );
  }
}

class _Lead extends StatelessWidget {
  const _Lead({required this.model, required this.onAddPhoto});

  final IngredientsViewModel model;
  final VoidCallback onAddPhoto;

  @override
  Widget build(BuildContext context) {
    final count = model.items.length;
    final (title, hint) = switch (model.status) {
      LoadStatus.loading => ('A ver a tua foto', 'Demora só uns segundos.'),
      LoadStatus.error => ('Algo correu mal', 'A tua foto não se perdeu.'),
      LoadStatus.ready when count == 0 => (
        'Sem ingredientes',
        'Adiciona pelo menos um para veres receitas.',
      ),
      LoadStatus.ready => (
        count == 1 ? '1 ingrediente' : '$count ingredientes',
        'Toca num ingrediente para o corrigir.',
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          container: true,
          liveRegion: true, // says the new count once a photo is read
          child: Text(title, style: context.text.headlineMedium),
        ),
        const SizedBox(height: 8),
        Text(hint, style: context.text.bodyMedium),
        const SampleDataNote(),
        const SizedBox(height: 14),
        PhotoStrip(model: model, onAdd: onAddPhoto),
      ],
    );
  }
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow({required this.item, required this.onTap});

  final Ingredient item;
  final VoidCallback onTap;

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
              Text(item.quantityLabel, style: context.text.bodyMedium),
            ],
          ),
        ),
      ),
    ),
  );
}
