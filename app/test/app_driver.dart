import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snapplate/app.dart';
import 'package:snapplate/ingredients/ingredient_repository.dart';
import 'package:snapplate/recipes/recipe_repository.dart';

import 'fakes.dart';

const portrait = Size(360, 740);
const landscape = Size(740, 360);

Future<void> start(
  WidgetTester tester, {
  Size size = portrait,
  FakePhotoService? photos,
  IngredientService ingredients = const SampleIngredientService(
    delay: Duration.zero,
  ),
  FakeProfileService? profile,
  RecipeService recipes = const SampleRecipeService(delay: Duration.zero),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    SnapplateApp(
      photoService: photos ?? FakePhotoService(),
      ingredientService: ingredients,
      recipeService: recipes,
      profileService: profile ??= FakeProfileService(),
      profile: profile.saved,
      version: '1.2.3',
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

/// The real font: the test default is wider and would hide or fake overflows.
Future<void> loadAppFont() async {
  final font = FontLoader('IBM Plex Sans')
    ..addFont(rootBundle.load('assets/fonts/IBMPlexSans.ttf'));
  await font.load();
}
