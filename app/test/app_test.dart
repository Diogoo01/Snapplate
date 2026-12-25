import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snapplate/app.dart';
import 'package:snapplate/core/app_theme.dart';
import 'package:snapplate/ingredients/ingredient_repository.dart';
import 'package:snapplate/recipes/recipe_repository.dart';

import 'fakes.dart';

const portrait = Size(360, 740);
const landscape = Size(740, 360);

Future<void> start(
  WidgetTester tester, {
  Size size = portrait,
  FakePhotoService? photos,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    SnapplateApp(
      photoService: photos ?? FakePhotoService(),
      ingredientService: const SampleIngredientService(delay: Duration.zero),
      recipeService: const SampleRecipeService(delay: Duration.zero),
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

/// Photo, ingredients, recipes, one recipe and back.
Future<void> walkThrough(WidgetTester tester) async {
  await tapText(tester, 'Tirar foto');
  expect(find.text('5 ingredientes'), findsOneWidget);
  await tapText(tester, 'Confirmar');
  await tapText(tester, 'Ver receitas');
  expect(find.text('3 ideias para hoje'), findsOneWidget);
  await tapText(tester, 'Omelete de queijo');
  expect(find.text('Preparação'), findsOneWidget);
  // With large text the page may be scrolled down to the button.
  await tester.scrollUntilVisible(
    find.byTooltip('Voltar'),
    -100,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(find.byTooltip('Voltar'));
  await tester.pumpAndSettle();
  // The list keeps its scroll position, so the title can be off screen.
  expect(find.text('Omelete de queijo'), findsOneWidget);
}

void main() {
  // The real font: the test default is wider and would hide or fake overflows.
  setUpAll(() async {
    final font = FontLoader('IBM Plex Sans')
      ..addFont(rootBundle.load('assets/fonts/IBMPlexSans.ttf'));
    await font.load();
  });

  // A layout overflow makes a widget test fail, so these cover every screen.
  for (final (name, size) in [
    ('portrait', portrait),
    ('landscape', landscape),
    ('small phone', const Size(320, 568)),
    ('small phone on its side', const Size(568, 320)),
    ('tablet', const Size(800, 1280)),
  ]) {
    testWidgets('whole flow fits: $name', (tester) async {
      await start(tester, size: size);
      await walkThrough(tester);
    });

    testWidgets('whole flow fits with large text: $name', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await start(tester, size: size);
      await walkThrough(tester);
    });
  }

  testWidgets('turning the phone keeps the edited list', (tester) async {
    await start(tester);
    await tapText(tester, 'Tirar foto');
    await tapText(tester, 'Leite');
    await tapText(tester, 'Remover');
    expect(find.text('4 ingredientes'), findsOneWidget);

    tester.view.physicalSize = landscape;
    await tester.pumpAndSettle();
    expect(find.text('4 ingredientes'), findsOneWidget);
    expect(find.text('Leite'), findsNothing);

    tester.view.physicalSize = portrait;
    await tester.pumpAndSettle();
    expect(find.text('4 ingredientes'), findsOneWidget);
  });

  testWidgets('turning the phone keeps a half-filled form', (tester) async {
    await start(tester);
    await tapText(tester, 'Tirar foto');
    await tapText(tester, 'Adicionar');
    await tester.enterText(find.byType(TextFormField).first, 'Tomate');
    tester.view.physicalSize = landscape;
    tester.view.viewInsets = const FakeViewPadding(bottom: 180);
    await tester.pumpAndSettle();
    await tapText(tester, 'Guardar');
    expect(find.text('Tomate'), findsOneWidget);
    expect(find.text('6 ingredientes'), findsOneWidget);
  });

  testWidgets('the form explains invalid values', (tester) async {
    await start(tester);
    await tapText(tester, 'Tirar foto');
    await tapText(tester, 'Adicionar');
    await tester.enterText(find.byType(TextFormField).at(1), '0');
    await tapText(tester, 'Guardar');
    expect(find.text('Escreve o nome do ingrediente'), findsOneWidget);
    expect(find.text('Usa um número maior que 0'), findsOneWidget);
  });

  testWidgets('follows the dark theme of the phone', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await start(tester);
    Color? background() =>
        tester.widget<Material>(find.byType(Material).first).color;
    expect(background(), AppColors.dark.background);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(background(), AppColors.light.background);
  });

  test('text is readable in both themes (WCAG AA)', () {
    double ratio(Color a, Color b) {
      final l = [a.computeLuminance(), b.computeLuminance()]..sort();
      return (l[1] + 0.05) / (l[0] + 0.05);
    }

    for (final c in [AppColors.light, AppColors.dark]) {
      for (final surface in [c.background, c.surface]) {
        expect(ratio(c.ink, surface), greaterThan(4.5));
        expect(ratio(c.muted, surface), greaterThan(4.5));
      }
    }
    expect(ratio(AppColors.onAccent, AppColors.accent), greaterThan(4.5));
  });

  testWidgets('says when the camera does not open', (tester) async {
    await start(tester, photos: FakePhotoService(fails: true));
    await tapText(tester, 'Tirar foto');
    expect(
      find.textContaining('Não foi possível abrir a câmara'),
      findsOneWidget,
    );
  });

  testWidgets('recovers a photo if Android closed the app', (tester) async {
    await start(tester, photos: FakePhotoService(lost: testPhoto));
    expect(find.text('5 ingredientes'), findsOneWidget);
  });
}
