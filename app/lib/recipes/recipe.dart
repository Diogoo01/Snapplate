import 'package:flutter/foundation.dart';

/// Same fields as spike-s4/recipe.schema.json.
@immutable
class Recipe {
  const Recipe({
    required this.name,
    required this.servings,
    required this.timeMinutes,
    required this.kcalPerServing,
    required this.ingredients,
    required this.steps,
  });

  final String name;
  final int servings;
  final int timeMinutes;
  final int kcalPerServing;
  final List<RecipeIngredient> ingredients;
  final List<String> steps;
}

@immutable
class RecipeIngredient {
  const RecipeIngredient(this.name, this.grams);

  final String name;
  final int grams;
}
