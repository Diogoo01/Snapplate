import 'package:material_ui/material_ui.dart';

import '../core/adaptive_page.dart';
import '../core/app_theme.dart';
import '../core/widgets.dart';
import 'recipe.dart';

class RecipeScreen extends StatelessWidget {
  const RecipeScreen({super.key, required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AdaptivePage(
      onBack: () => Navigator.pop(context),
      lead: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(recipe.name, style: context.text.headlineMedium),
          const SizedBox(height: 16),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 8,
            children: [
              Text(
                '${recipe.kcalPerServing}',
                style: context.text.displaySmall,
              ),
              Text('kcal por dose', style: context.text.bodyMedium),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${recipe.timeMinutes} min, '
            '${recipe.servings == 1 ? '1 dose' : '${recipe.servings} doses'}',
            style: context.text.bodyMedium,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DividedColumn(
              children: [
                for (final item in recipe.ingredients)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(item.name, style: context.text.bodyLarge),
                        ),
                        const SizedBox(width: 12),
                        Text('${item.grams} g', style: context.text.bodyMedium),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Preparação', style: context.text.titleMedium),
          for (final (index, step) in recipe.steps.indexed)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${index + 1}', style: context.text.labelLarge),
                  const SizedBox(width: 12),
                  Expanded(child: Text(step, style: context.text.bodyLarge)),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}
