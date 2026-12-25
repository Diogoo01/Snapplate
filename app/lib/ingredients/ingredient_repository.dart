import 'dart:typed_data';

import 'ingredient.dart';

abstract interface class IngredientService {
  Future<List<Ingredient>> identify(Uint8List photo);
}

/// Made-up answers, whatever the photo: they alternate, and the milk is in both
/// so that the review of repeated ingredients can be tried. The Worker comes
/// later.
class SampleIngredientService implements IngredientService {
  SampleIngredientService({this.delay = const Duration(milliseconds: 900)});

  final Duration delay;
  int _calls = 0;

  static const answers = [
    [
      Ingredient(name: 'Ovos', amount: 6, unit: 'unidade', confidence: 0.98),
      Ingredient(name: 'Leite', amount: 1, unit: 'l', confidence: 0.95),
      Ingredient(name: 'Cenouras', amount: 4, unit: 'unidade', confidence: 0.9),
      Ingredient(name: 'Arroz', amount: 500, unit: 'g', confidence: 0.88),
      Ingredient(name: 'Queijo', amount: 200, unit: 'g', confidence: 0.55),
    ],
    [
      Ingredient(name: 'Atum', amount: 2, unit: 'embalagem', confidence: 0.93),
      Ingredient(name: 'Leite', amount: 1, unit: 'l', confidence: 0.9),
      Ingredient(name: 'Massa', amount: 500, unit: 'g', confidence: 0.91),
      Ingredient(name: 'Tomates', amount: 3, unit: 'unidade', confidence: 0.86),
    ],
  ];

  @override
  Future<List<Ingredient>> identify(Uint8List photo) async {
    final answer = answers[_calls++ % answers.length];
    await Future<void>.delayed(delay);
    return answer;
  }
}

class IngredientRepository {
  const IngredientRepository(this._service);

  final IngredientService _service;

  Future<List<Ingredient>> identify(Uint8List photo) =>
      _service.identify(photo);
}
