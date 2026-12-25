import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/adaptive_page.dart';
import '../core/app_theme.dart';
import '../core/widgets.dart';
import 'recipe.dart';
import 'recipe_screen.dart';
import 'recipes_view_model.dart';

class RecipesScreen extends StatelessWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<RecipesViewModel>();
    final count = model.recipes.length;
    final (title, hint) = switch (model.status) {
      RecipesStatus.idle => (
        'Ainda sem receitas',
        'Tira uma foto ao frigorífico para receberes ideias.',
      ),
      RecipesStatus.loading => ('A pensar em ideias', 'Só com o que tens.'),
      RecipesStatus.error => ('Algo correu mal', 'A tua lista não se perdeu.'),
      RecipesStatus.ready when count == 0 => (
        'Nenhuma ideia desta vez',
        'Tira outra foto e adiciona à lista o que faltar.',
      ),
      RecipesStatus.ready => (
        count == 1 ? '1 ideia para hoje' : '$count ideias para hoje',
        'Primeiro as que usam mais do que tens.',
      ),
    };
    return AdaptivePage(
      reserveForNav: true,
      lead: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.text.headlineMedium),
          const SizedBox(height: 8),
          Text(hint, style: context.text.bodyMedium),
          if (model.status == RecipesStatus.ready) const SampleDataNote(),
        ],
      ),
      body: switch (model.status) {
        RecipesStatus.idle => const SizedBox.shrink(),
        RecipesStatus.loading => const LoadStateView.loading(
          'A escolher receitas…',
        ),
        RecipesStatus.error => LoadStateView.error(
          'Não foi possível criar receitas. Verifica a ligação à internet.',
          onRetry: model.retry,
        ),
        RecipesStatus.ready => Column(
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
      },
    );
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
