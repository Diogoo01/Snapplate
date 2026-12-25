import 'dart:typed_data';

import 'ingredient.dart';

abstract interface class IngredientService {
  Future<List<Ingredient>> identify(Uint8List photo);
}

/// Always the same answer, whatever the photo. The Worker comes later.
class SampleIngredientService implements IngredientService {
  const SampleIngredientService({
    this.delay = const Duration(milliseconds: 900),
  });

  final Duration delay;

  @override
  Future<List<Ingredient>> identify(Uint8List photo) async {
    await Future<void>.delayed(delay);
    return const [
      Ingredient(name: 'Ovos', amount: 6, unit: 'unidade', confidence: 0.98),
      Ingredient(name: 'Leite', amount: 1, unit: 'l', confidence: 0.95),
      Ingredient(name: 'Cenouras', amount: 4, unit: 'unidade', confidence: 0.9),
      Ingredient(name: 'Arroz', amount: 500, unit: 'g', confidence: 0.88),
      Ingredient(name: 'Queijo', amount: 200, unit: 'g', confidence: 0.55),
    ];
  }
}

class IngredientRepository {
  const IngredientRepository(this._service);

  final IngredientService _service;

  Future<List<Ingredient>> identify(Uint8List photo) =>
      _service.identify(photo);
}
