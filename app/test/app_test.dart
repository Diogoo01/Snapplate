import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snapplate/app.dart';
import 'package:snapplate/core/app_theme.dart';
import 'package:snapplate/core/floating_nav.dart';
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
      expect(ratio(c.navMuted, c.nav), greaterThan(4.5));
      expect(ratio(c.navActive, c.nav), greaterThan(4.5));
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

  testWidgets('says when a lost photo cannot be recovered', (tester) async {
    await start(tester, photos: FakePhotoService(lostFails: true));
    expect(
      find.textContaining('Não foi possível recuperar a última foto'),
      findsOneWidget,
    );
  });

  testWidgets('the system bars do not cover the sheet buttons', (tester) async {
    await start(tester);
    tester.view.padding = const FakeViewPadding(bottom: 48);
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    await tapText(tester, 'Tirar foto');
    await tapText(tester, 'Leite');
    final remove = find.widgetWithText(TextButton, 'Remover');
    expect(tester.getBottomLeft(remove).dy, lessThanOrEqualTo(740 - 48));

    // The keyboard covers the navigation bar, so only the keyboard counts.
    tester.view.padding = FakeViewPadding.zero;
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    await tester.ensureVisible(remove);
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(remove).dy, 740 - 300 - 16);
  });

  for (final (name, size) in [
    ('portrait', portrait),
    ('landscape', landscape),
    ('small phone', const Size(320, 568)),
    ('small phone on its side', const Size(568, 320)),
  ]) {
    testWidgets('navigation buttons are evenly spaced: $name', (tester) async {
      await start(tester, size: size);
      final nav = tester.getRect(find.byType(FloatingNav));
      final along = size.width > size.height
          ? (Offset o) => o.dy
          : (Offset o) => o.dx;
      final centres = [
        for (final label in ['Início', 'Receitas', 'Tirar foto', 'Perfil'])
          along(tester.getCenter(find.byTooltip(label))),
      ];
      final gaps = [for (var i = 1; i < 4; i++) centres[i] - centres[i - 1]];
      expect(gaps, everyElement(moreOrLessEquals(gaps.first, epsilon: 0.1)));
      // Free space between the outer buttons and the ends of the capsule.
      expect(centres.first - along(nav.topLeft) - 26, greaterThan(12));
      expect(along(nav.bottomRight) - centres.last - 26, greaterThan(12));
    });
  }

  testWidgets('only the current tab uses the accent', (tester) async {
    await start(tester);
    Color? colour(String label) => IconTheme.of(
      tester.element(
        find.descendant(of: find.byTooltip(label), matching: find.byType(Icon)),
      ),
    ).color;
    for (final current in ['Receitas', 'Perfil', 'Início']) {
      await tester.tap(find.byTooltip(current));
      await tester.pumpAndSettle();
      for (final label in ['Início', 'Receitas', 'Tirar foto', 'Perfil']) {
        expect(
          colour(label),
          label == current
              ? AppColors.light.navActive
              : AppColors.light.navMuted,
          reason: '$label while on $current',
        );
      }
    }
  });

  testWidgets('the profile tab opens and is marked as selected', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.byTooltip('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Perfil'), findsOneWidget);
    expect(
      tester.getSemantics(find.byTooltip('Perfil')),
      isSemantics(isSelected: true, isButton: true),
    );
    expect(
      tester.getSemantics(find.byTooltip('Início')),
      isSemantics(isSelected: false),
    );
  });

  testWidgets('the navigation keeps a gap above the system bar', (
    tester,
  ) async {
    await start(tester);
    tester.view.padding = const FakeViewPadding(bottom: 48);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(FloatingNav)).bottom, 740 - 48 - 16);
  });

  testWidgets('system bar icons contrast with the theme', (tester) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await start(tester);
    for (final (theme, icons, colors) in [
      (Brightness.light, Brightness.dark, AppColors.light),
      (Brightness.dark, Brightness.light, AppColors.dark),
    ]) {
      tester.platformDispatcher.platformBrightnessTestValue = theme;
      await tester.pumpAndSettle();
      final style = SystemChrome.latestStyle!;
      expect(style.statusBarIconBrightness, icons);
      expect(style.systemNavigationBarIconBrightness, icons);
      expect(style.systemNavigationBarContrastEnforced, isFalse);
      expect(style.systemNavigationBarColor, colors.background);
    }
  });

  testWidgets('turning the phone and back keeps the scroll', (tester) async {
    const upright = Size(320, 568);
    const onItsSide = Size(568, 320);
    Future<void> turn(Size size) async {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
    }

    double top(String text) =>
        tester.getTopLeft(find.text(text, skipOffstage: false)).dy;

    await start(tester, size: upright);
    await tester.drag(find.text('Boa luz'), const Offset(0, -120));
    await tester.pumpAndSettle();
    final home = top('Boa luz');
    await turn(onItsSide);
    await turn(upright);
    expect(top('Boa luz'), home);

    await tapText(tester, 'Tirar foto');
    await tapText(tester, 'Confirmar');
    await tapText(tester, 'Ver receitas');
    // Each tab keeps its own position.
    await tester.drag(find.text('3 ideias para hoje'), const Offset(0, -15));
    await tester.pumpAndSettle();
    List<double> tabs() => [top('Boa luz'), top('3 ideias para hoje')];
    final before = tabs();
    await turn(onItsSide);
    await turn(upright);
    expect(tabs(), before);

    await tapText(tester, 'Omelete de queijo');
    await turn(onItsSide);
    await tester.drag(find.text('Preparação'), const Offset(0, -100));
    await tester.pumpAndSettle();
    final steps = top('Preparação');
    await turn(upright);
    await turn(onItsSide);
    expect(top('Preparação'), steps);
  });

  testWidgets('a new list of recipes starts at the top', (tester) async {
    const upright = Size(320, 568);
    await start(tester, size: upright);
    Future<void> newRecipes() async {
      await tapText(tester, 'Confirmar');
      await tapText(tester, 'Ver receitas');
    }

    double title() => tester.getTopLeft(find.text('3 ideias para hoje')).dy;

    await tapText(tester, 'Tirar foto');
    await newRecipes();
    final atTop = title();
    await tester.drag(find.text('3 ideias para hoje'), const Offset(0, -15));
    await tester.pumpAndSettle();
    expect(title(), lessThan(atTop));

    await tester.tap(find.byTooltip('Tirar foto'));
    await tester.pumpAndSettle();
    await newRecipes();
    tester.view.physicalSize = const Size(568, 320);
    await tester.pumpAndSettle();
    tester.view.physicalSize = upright;
    await tester.pumpAndSettle();
    expect(title(), atTop);
  });

  testWidgets('without recipes, the suggested way out works', (tester) async {
    await start(tester);
    await tapText(tester, 'Tirar foto');
    await tapText(tester, 'Ovos');
    await tapText(tester, 'Remover');
    await tapText(tester, 'Confirmar');
    await tapText(tester, 'Ver receitas');
    expect(
      find.text('Tira outra foto e adiciona à lista o que faltar.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Tirar foto'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Ovos');
    await tapText(tester, 'Remover');
    await tapText(tester, 'Adicionar');
    await tester.enterText(find.byType(TextFormField).first, 'Ovos');
    await tapText(tester, 'Guardar');
    await tapText(tester, 'Confirmar');
    await tapText(tester, 'Ver receitas');
    expect(find.text('3 ideias para hoje'), findsOneWidget);
  });

  testWidgets('screen readers hear which ingredient to confirm', (
    tester,
  ) async {
    await start(
      tester,
      ingredients: FakeIngredientService([eggs, doubtfulCheese]),
    );
    await tapText(tester, 'Tirar foto');
    expect(find.bySemanticsLabel('Confirmar Queijo'), findsOneWidget);
  });

  testWidgets('errors are announced and recipes can be retried', (
    tester,
  ) async {
    void expectAnnounced(String message) => expect(
      tester.getSemantics(find.textContaining(message)),
      isSemantics(isLiveRegion: true),
    );

    final photos = FakePhotoService(fails: true);
    var calls = 0;
    await start(
      tester,
      photos: photos,
      ingredients: FakeIngredientService([eggs], failures: 1),
      recipes: FakeRecipeService(
        (_) async => calls++ == 0
            ? throw Exception('busy')
            : [
                recipe('Ovo cozido', ['Ovos']),
              ],
      ),
    );
    await tapText(tester, 'Tirar foto');
    expectAnnounced('Não foi possível abrir a câmara');

    photos.fails = false;
    await tapText(tester, 'Tirar foto');
    expectAnnounced('Não foi possível ler a foto');
    await tapText(tester, 'Tentar outra vez');
    await tapText(tester, 'Ver receitas');
    expectAnnounced('Não foi possível criar receitas');
    await tapText(tester, 'Tentar outra vez');
    expect(find.text('Ovo cozido'), findsOneWidget);
  });
}
