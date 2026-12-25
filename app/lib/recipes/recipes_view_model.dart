import 'package:flutter/foundation.dart';

import '../ingredients/ingredient.dart';
import 'recipe.dart';
import 'recipe_repository.dart';

enum RecipesStatus { idle, loading, ready, error }

class RecipesViewModel extends ChangeNotifier {
  RecipesViewModel(this._repository);

  final RecipeRepository _repository;

  RecipesStatus _status = RecipesStatus.idle;
  List<Recipe> _recipes = const [];
  List<Ingredient> _home = const [];
  int _request = 0;

  RecipesStatus get status => _status;
  List<Recipe> get recipes => _recipes;
  int get homeCount => _home.length;

  /// How many of the user's own ingredients [recipe] uses up.
  int usedCount(Recipe recipe) {
    final names = {for (final i in recipe.ingredients) i.name.toLowerCase()};
    return _home.where((i) => names.contains(i.name.toLowerCase())).length;
  }

  Future<void> suggest(List<Ingredient> ingredients) async {
    final request = ++_request;
    _home = ingredients;
    _status = RecipesStatus.loading;
    notifyListeners();
    try {
      final recipes = await _repository.suggest(ingredients);
      if (request != _request) return; // a newer list replaced this one
      // Waste less: recipes that use more of what is at home come first.
      _recipes = [...recipes]
        ..sort((a, b) => usedCount(b).compareTo(usedCount(a)));
      _status = RecipesStatus.ready;
    } on Exception {
      if (request != _request) return;
      _status = RecipesStatus.error;
    }
    notifyListeners();
  }

  Future<void> retry() => suggest(_home);
}
