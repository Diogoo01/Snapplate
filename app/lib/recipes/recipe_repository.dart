import '../ingredients/ingredient.dart';
import 'recipe.dart';

abstract interface class RecipeService {
  /// Recipes that only use [ingredients], plus salt, pepper and water.
  Future<List<Recipe>> suggest(List<Ingredient> ingredients);
}

/// Fixed recipes, filtered by what the user kept in the list.
class SampleRecipeService implements RecipeService {
  const SampleRecipeService({this.delay = const Duration(milliseconds: 900)});

  final Duration delay;

  @override
  Future<List<Recipe>> suggest(List<Ingredient> ingredients) async {
    await Future<void>.delayed(delay);
    final home = {for (final item in ingredients) item.name.toLowerCase()};
    return [
      for (final recipe in _recipes)
        if (recipe.ingredients.every(
          (i) => home.contains(i.name.toLowerCase()),
        ))
          recipe,
    ];
  }

  static const _recipes = [
    Recipe(
      name: 'Arroz de cenoura com ovo',
      servings: 2,
      timeMinutes: 25,
      kcalPerServing: 385,
      ingredients: [
        RecipeIngredient('Arroz', 160),
        RecipeIngredient('Cenouras', 200),
        RecipeIngredient('Ovos', 110),
      ],
      steps: [
        'Rala as cenouras e salteia-as 5 minutos com um pouco de água.',
        'Junta o arroz, o dobro do volume de água e uma pitada de sal. Coze 12 minutos.',
        'Mexe os ovos à parte e envolve-os no arroz mesmo antes de servir.',
      ],
    ),
    Recipe(
      name: 'Gratinado de arroz e cenoura',
      servings: 3,
      timeMinutes: 40,
      kcalPerServing: 300,
      ingredients: [
        RecipeIngredient('Arroz', 150),
        RecipeIngredient('Cenouras', 150),
        RecipeIngredient('Queijo', 60),
        RecipeIngredient('Leite', 100),
        RecipeIngredient('Ovos', 55),
      ],
      steps: [
        'Coze o arroz com as cenouras às rodelas durante 12 minutos.',
        'Bate o ovo com o leite, sal e pimenta, e envolve no arroz escorrido.',
        'Cobre com o queijo ralado e leva ao forno a 200 °C durante 20 minutos.',
      ],
    ),
    Recipe(
      name: 'Omelete de queijo',
      servings: 1,
      timeMinutes: 10,
      kcalPerServing: 385,
      ingredients: [
        RecipeIngredient('Ovos', 165),
        RecipeIngredient('Queijo', 40),
      ],
      steps: [
        'Bate os ovos com sal e pimenta.',
        'Deita-os numa frigideira antiaderente quente e deixa prender 2 minutos.',
        'Junta o queijo, dobra a omelete e serve.',
      ],
    ),
    Recipe(
      name: 'Massa com atum e tomate',
      servings: 2,
      timeMinutes: 20,
      kcalPerServing: 375,
      ingredients: [
        RecipeIngredient('Massa', 160),
        RecipeIngredient('Atum', 120),
        RecipeIngredient('Tomates', 250),
      ],
      steps: [
        'Coze a massa em água com sal durante 10 minutos.',
        'Corta os tomates e deixa-os amolecer numa frigideira 5 minutos.',
        'Junta o atum escorrido e a massa, envolve e serve.',
      ],
    ),
  ];
}

class RecipeRepository {
  const RecipeRepository(this._service);

  final RecipeService _service;

  Future<List<Recipe>> suggest(List<Ingredient> ingredients) =>
      _service.suggest(ingredients);
}
