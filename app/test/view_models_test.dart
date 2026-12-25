import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:snapplate/ingredients/ingredient.dart';
import 'package:snapplate/ingredients/ingredient_repository.dart';
import 'package:snapplate/ingredients/ingredients_view_model.dart';
import 'package:snapplate/photo/photo_service.dart';
import 'package:snapplate/photo/photo_view_model.dart';
import 'package:snapplate/recipes/recipe.dart';
import 'package:snapplate/recipes/recipe_repository.dart';
import 'package:snapplate/recipes/recipes_view_model.dart';

import 'fakes.dart';

class _SlowPhotoService extends FakePhotoService {
  final answer = Completer<Uint8List?>();
  int calls = 0;

  @override
  Future<Uint8List?> pick(PhotoSource source) {
    calls++;
    return answer.future;
  }
}

class _FailedRecoveryPicker extends ImagePicker {
  @override
  Future<LostDataResponse> retrieveLostData() async =>
      LostDataResponse(exception: PlatformException(code: 'lost'));
}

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

      expect(model.pending.length, 1);
      expect(model.canContinue, isFalse);
      model.confirm(1);
      expect(model.pending.length, 0);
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

  group('PhotoViewModel', () {
    test('ignores a second request while the first is open', () async {
      final service = _SlowPhotoService();
      final model = PhotoViewModel(service);
      final first = model.pick(PhotoSource.camera);
      expect(await model.pick(PhotoSource.gallery), isNull);
      expect(service.calls, 1);

      service.answer.complete(testPhoto);
      expect(await first, testPhoto);
      await model.pick(PhotoSource.gallery);
      expect(service.calls, 2);
    });

    test('reports the error Android returns for a lost photo', () async {
      final model = PhotoViewModel(
        ImagePickerPhotoService(_FailedRecoveryPicker()),
      );
      expect(await model.recoverLost(), isNull);
      expect(model.error, isNotNull);
    });
  });

  group('RecipesViewModel', () {
    test('can try again with the same list after an error', () async {
      final requests = <List<Ingredient>>[];
      final model = RecipesViewModel(
        RecipeRepository(
          FakeRecipeService((ingredients) async {
            requests.add(ingredients);
            if (requests.length == 1) throw Exception('busy');
            return [
              recipe('Ovo', ['Ovos']),
            ];
          }),
        ),
      );
      await model.suggest([eggs]);
      expect(model.status, RecipesStatus.error);
      await model.retry();
      expect(model.status, RecipesStatus.ready);
      expect(requests, [
        [eggs],
        [eggs],
      ]);
    });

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
    for (final answer in SampleIngredientService.answers) {
      expect(await service.suggest(answer), isNotEmpty);
    }
    expect(await service.suggest([eggs]), isEmpty);
    final found = await service.suggest([eggs, doubtfulCheese]);
    expect(found.single.name, 'Omelete de queijo');
  });
}
