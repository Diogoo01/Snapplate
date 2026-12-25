import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snapplate/core/floating_nav.dart';
import 'package:snapplate/photo/photo_service.dart';
import 'package:snapplate/recipes/recipe.dart';

import 'app_driver.dart';
import 'fakes.dart';

Future<void> openRecipes(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Receitas'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFont);

  for (final (name, size) in [
    ('portrait', portrait),
    ('landscape', landscape),
    ('small phone', const Size(320, 568)),
    ('small phone on its side', const Size(568, 320)),
    ('tablet', const Size(800, 1280)),
  ]) {
    testWidgets('the empty page is centred beside the navigation: $name', (
      tester,
    ) async {
      await start(tester, size: size);
      await openRecipes(tester);
      final nav = tester.getRect(find.byType(FloatingNav));
      final message = tester
          .getRect(find.byType(CircleAvatar))
          .expandToInclude(tester.getRect(find.byType(FilledButton)));
      expect(message.overlaps(nav), isFalse);
      final sideways = size.width > size.height;
      final free = Size(
        size.width - (sideways ? 96 : 0),
        size.height - (sideways ? 0 : 96),
      );
      expect(message.center.dx, moreOrLessEquals(free.width / 2, epsilon: 1));
      expect(message.center.dy, moreOrLessEquals(free.height / 2, epsilon: 1));
    });

    testWidgets('every state fits with large text: $name', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      var answers = 0;
      final second = Completer<List<Recipe>>();
      await start(
        tester,
        size: size,
        recipes: FakeRecipeService(
          (_) =>
              answers++ == 0 ? Future.error(Exception('busy')) : second.future,
        ),
      );
      await openRecipes(tester);
      await tapText(tester, 'Tirar foto');
      await tapText(tester, 'Está certo');
      await tapText(tester, 'Ver receitas');
      expect(find.text('Algo correu mal'), findsOneWidget);
      await tester.ensureVisible(find.text('Tentar outra vez'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tentar outra vez'));
      await tester.pump(); // the progress indicator never settles
      expect(find.text('A preparar sugestões'), findsOneWidget);
      double top() => tester.getTopLeft(find.byType(CircleAvatar)).dy;
      expect(top(), greaterThanOrEqualTo(0));
      second.complete([]);
      await tester.pumpAndSettle();
      expect(top(), greaterThanOrEqualTo(0));
      expect(find.text('Sem sugestões'), findsOneWidget);
      await tapText(tester, 'Tirar foto');
      expect(find.text('5 ingredientes'), findsOneWidget);
    });
  }

  testWidgets('the button on the empty page opens the camera', (tester) async {
    final photos = FakePhotoService();
    await start(tester, photos: photos);
    await openRecipes(tester);
    await tapText(tester, 'Tirar foto');
    expect(photos.source, PhotoSource.camera);
  });

  testWidgets('says that it is working until the recipes arrive', (
    tester,
  ) async {
    final answer = Completer<List<Recipe>>();
    await start(
      tester,
      ingredients: FakeIngredientService([eggs]),
      recipes: FakeRecipeService((_) => answer.future),
    );
    await tapText(tester, 'Tirar foto');
    await tester.tap(find.text('Ver receitas'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('A preparar sugestões'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    answer.complete([
      recipe('Ovo cozido', ['Ovos']),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('A preparar sugestões'), findsNothing);
    expect(find.text('Escolhe o que vais cozinhar'), findsOneWidget);
    expect(find.text('Ovo cozido'), findsOneWidget);
  });

  testWidgets('screen readers hear when there are no suggestions', (
    tester,
  ) async {
    await start(
      tester,
      ingredients: FakeIngredientService([eggs]),
      recipes: FakeRecipeService((_) async => []),
    );
    await tapText(tester, 'Tirar foto');
    await tapText(tester, 'Ver receitas');
    expect(
      tester.getSemantics(find.text('Sem sugestões')),
      isSemantics(isLiveRegion: true),
    );
  });
}
