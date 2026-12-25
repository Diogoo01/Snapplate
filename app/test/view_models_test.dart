import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:snapplate/ingredients/ingredient.dart';
import 'package:snapplate/ingredients/ingredient_repository.dart';
import 'package:snapplate/ingredients/ingredients_view_model.dart';
import 'package:snapplate/recipes/recipe.dart';
import 'package:snapplate/recipes/recipe_repository.dart';
import 'package:snapplate/recipes/recipes_view_model.dart';

import 'fakes.dart';

void main() {
  group('amounts', () {
    test('accept comma and dot, reject zero and text', () {
      expect(parseAmount('1,5'), 1.5);
      expect(parseAmount(' 1.5 '), 1.5);
      expect(parseAmount('0'), isNull);
      expect(parseAmount('-2'), isNull);
      expect(parseAmount('muito'), isNull);
      expect(parseAmount('Infinity'), isNull);
    });

    test('are shown the Portuguese way', () {
      expect(eggs.quantityLabel, '6');
      expect(
        const Ingredient(name: 'Leite', amount: 1.5, unit: 'l').quantityLabel,
        '1,5 l',
      );
    });
  });

  group('IngredientsViewModel', () {
    IngredientsViewModel build(FakeIngredientService service) =>
        IngredientsViewModel(IngredientRepository(service), testPhoto);

    test('asks to confirm doubtful items before continuing', () async {
      final model = build(FakeIngredientService([eggs, doubtfulCheese]));
      expect(model.status, LoadStatus.loading);
      await pumpEventQueue();

      expect(model.pendingCount, 1);
      expect(model.canContinue, isFalse);
      model.confirm(1);
      expect(model.pendingCount, 0);
      expect(model.canContinue, isTrue);
    });

    test('cannot continue with an empty list', () async {
      final model = build(FakeIngredientService([eggs]));
      await pumpEventQueue();
      model.remove(0);
      expect(model.canContinue, isFalse);
      model.add(rice);
      expect(model.canContinue, isTrue);
    });

    test('can try again after an error', () async {
      final model = build(FakeIngredientService([eggs], failures: 1));
      await pumpEventQueue();
      expect(model.status, LoadStatus.error);
      await model.identify();
      expect(model.status, LoadStatus.ready);
    });

    test('closing the screen while loading is safe', () async {
      build(FakeIngredientService([eggs])).dispose();
      await pumpEventQueue();
    });
  });

  group('RecipesViewModel', () {
    test('puts recipes that use more of what is at home first', () async {
      final model = RecipesViewModel(
        RecipeRepository(
          FakeRecipeService(
            (_) async => [
              recipe('Ovo', ['Ovos']),
              recipe('Arroz com ovo', ['arroz', 'ovos']),
            ],
          ),
        ),
      );
      await model.suggest([eggs, rice]);
      expect(model.recipes.map((r) => r.name), ['Arroz com ovo', 'Ovo']);
      expect(model.usedCount(model.recipes.first), 2);
    });

    test('ignores an old answer that arrives late', () async {
      final answers = [Completer<List<Recipe>>(), Completer<List<Recipe>>()];
      var call = 0;
      final model = RecipesViewModel(
        RecipeRepository(FakeRecipeService((_) => answers[call++].future)),
      );
      final first = model.suggest([eggs]);
      final second = model.suggest([rice]);
      answers[1].complete([
        recipe('Nova', ['Arroz']),
      ]);
      answers[0].complete([
        recipe('Antiga', ['Ovos']),
      ]);
      await Future.wait([first, second]);
      expect(model.recipes.single.name, 'Nova');
    });
  });

  test('sample recipes only use what is at home', () async {
    const service = SampleRecipeService(delay: Duration.zero);
    expect(await service.suggest([eggs]), isEmpty);
    final found = await service.suggest([eggs, doubtfulCheese]);
    expect(found.single.name, 'Omelete de queijo');
  });
}
