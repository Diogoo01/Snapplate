import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/adaptive_page.dart';
import '../core/app_theme.dart';
import '../core/centered_message.dart';
import '../core/widgets.dart';
import 'recipe.dart';
import 'recipe_screen.dart';
import 'recipes_view_model.dart';

class RecipesScreen extends StatelessWidget {
  const RecipesScreen({super.key, required this.onTakePhoto});

  final VoidCallback onTakePhoto;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<RecipesViewModel>();
    return switch (model.status) {
      RecipesStatus.idle => CenteredMessage(
        icon: const Icon(Icons.restaurant_rounded),
        title: 'Sem receitas',
        text: 'Começa por uma foto do frigorífico ou da despensa.',
        action: 'Tirar foto',
        onAction: onTakePhoto,
      ),
      RecipesStatus.loading => const CenteredMessage(
        icon: CircularProgressIndicator(color: AppColors.accent),
        title: 'A preparar sugestões',
        text: 'Demora só alguns segundos.',
      ),
      RecipesStatus.error => CenteredMessage(
        icon: const Icon(Icons.wifi_off_rounded),
        title: 'Algo correu mal',
        text: 'Verifica a ligação à internet. A tua lista não se perdeu.',
        action: 'Tentar outra vez',
        onAction: model.retry,
        announce: true,
      ),
      RecipesStatus.ready when model.recipes.isEmpty => CenteredMessage(
        icon: const Icon(Icons.search_off_rounded),
        title: 'Sem sugestões',
        text: 'Tira outra foto e acrescenta à lista o que faltar.',
        action: 'Tirar foto',
        onAction: onTakePhoto,
        announce: true,
      ),
      RecipesStatus.ready => AdaptivePage(
        reserveForNav: true,
        lead: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Receitas', style: context.text.headlineMedium),
            const SizedBox(height: 6),
            Text(
              'Escolhe o que vais cozinhar',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.muted,
              ),
            ),
            const SampleDataNote(),
          ],
        ),
        body: Column(
          spacing: 12,
          children: [
            for (final recipe in model.recipes)
              _RecipeCard(
                recipe: recipe,
                used: model.usedCount(recipe),
                total: model.homeCount,
              ),
          ],
        ),
      ),
    };
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({
    required this.recipe,
    required this.used,
    required this.total,
  });

  final Recipe recipe;
  final int used;
  final int total;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => RecipeScreen(recipe: recipe)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(recipe.name, style: context.text.titleMedium),
        const SizedBox(height: 6),
        // Wraps instead of overflowing when the system text is large.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [
            Text('${recipe.timeMinutes} min', style: context.text.bodyMedium),
            Text(
              '${recipe.kcalPerServing} kcal por dose',
              style: context.text.labelLarge,
            ),
          ],
        ),
        const SizedBox(height: 12),
        ExcludeSemantics(
          child: Row(
            spacing: 4,
            children: [
              for (var i = 0; i < total; i++)
                Expanded(
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: i < used ? AppColors.accent : context.colors.line,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          used == total
              ? 'Usa todos os teus ingredientes'
              : 'Usa $used dos teus $total ingredientes',
          style: context.text.bodyMedium,
        ),
      ],
    ),
  );
}
