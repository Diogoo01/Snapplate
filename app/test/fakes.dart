import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:snapplate/ingredients/ingredient.dart';
import 'package:snapplate/ingredients/ingredient_repository.dart';
import 'package:snapplate/photo/photo_service.dart';
import 'package:snapplate/profile/profile.dart';
import 'package:snapplate/profile/profile_service.dart';
import 'package:snapplate/recipes/recipe.dart';
import 'package:snapplate/recipes/recipe_repository.dart';

/// 1x1 PNG.
final testPhoto = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

class FakePhotoService implements PhotoService {
  FakePhotoService({this.lost, this.fails = false, this.lostFails = false});

  Uint8List? lost;
  bool fails;
  bool lostFails;
  PhotoSource? source;

  @override
  Future<Uint8List?> pick(PhotoSource source) async {
    this.source = source;
    return fails ? throw Exception('no camera') : testPhoto;
  }

  @override
  Future<Uint8List?> recoverLost() async =>
      lostFails ? throw Exception('lost') : lost;
}

class FakeIngredientService implements IngredientService {
  FakeIngredientService(this.items, {this.failures = 0});

  final List<Ingredient> items;
  int failures;

  @override
  Future<List<Ingredient>> identify(Uint8List photo) async =>
      failures-- > 0 ? throw Exception('busy') : items;
}

class FakeRecipeService implements RecipeService {
  FakeRecipeService(this.answer);

  final Future<List<Recipe>> Function(List<Ingredient>) answer;

  @override
  Future<List<Recipe>> suggest(List<Ingredient> ingredients) =>
      answer(ingredients);
}

class FakeProfileService implements ProfileService {
  FakeProfileService([this.saved = const Profile()]);

  Profile saved;
  bool fails = false;
  int saves = 0;
  Completer<void>? slow;

  @override
  Future<Profile> load() async => saved;

  @override
  Future<void> save(Profile profile, {required Profile previous}) async {
    saves++;
    await slow?.future;
    if (fails) throw Exception('disk full');
    saved = profile;
  }
}

const eggs = Ingredient(name: 'Ovos', amount: 6, unit: 'unidade');
const rice = Ingredient(name: 'Arroz', amount: 500, unit: 'g');
const doubtfulCheese = Ingredient(
  name: 'Queijo',
  amount: 200,
  unit: 'g',
  confidence: 0.5,
);

Recipe recipe(String name, List<String> ingredients) => Recipe(
  name: name,
  servings: 1,
  timeMinutes: 10,
  kcalPerServing: 100,
  ingredients: [for (final i in ingredients) RecipeIngredient(i, 100)],
  steps: const ['Mistura tudo.'],
);
