import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snapplate/ingredients/ingredient.dart';
import 'package:snapplate/ingredients/pending_ingredients.dart';

import 'app_driver.dart';
import 'fakes.dart';

const doubtfulYoghurt = Ingredient(
  name: 'Iogurte',
  amount: 2,
  unit: 'unidade',
  confidence: 0.4,
);

Future<void> openList(
  WidgetTester tester,
  List<Ingredient> items, {
  Size size = portrait,
}) async {
  await start(tester, size: size, ingredients: FakeIngredientService(items));
  await tapText(tester, 'Tirar foto');
}

Finder inGroup(String text) => find.descendant(
  of: find.byType(PendingIngredients),
  matching: find.text(text),
);

bool canContinue(WidgetTester tester) => tester
    .widget<FilledButton>(find.widgetWithText(FilledButton, 'Ver receitas'))
    .enabled;

void main() {
  setUpAll(loadAppFont);

  testWidgets('explains which ingredients to review, above the others', (
    tester,
  ) async {
    await openList(tester, [eggs, doubtfulCheese, rice, doubtfulYoghurt]);
    expect(find.text('Confirma estes ingredientes'), findsOneWidget);
    expect(find.text('Faltam 2 por rever'), findsOneWidget);
    expect(inGroup('Queijo'), findsOneWidget);
    expect(inGroup('Iogurte'), findsOneWidget);
    expect(inGroup('Ovos'), findsNothing);
    expect(canContinue(tester), isFalse);
    expect(
      tester.getRect(find.byType(PendingIngredients)).bottom,
      lessThan(tester.getRect(find.text('Ovos')).top),
    );

    // The second one: the position in the group is not the one in the list.
    await tester.tap(find.bySemanticsLabel('Iogurte está certo'));
    await tester.pump(PendingIngredients.pause);
    await tester.pumpAndSettle();
    expect(find.text('Confirma este ingrediente'), findsOneWidget);
    expect(find.text('Falta 1 por rever'), findsOneWidget);
    expect(inGroup('Iogurte'), findsNothing);
    expect(inGroup('Queijo'), findsOneWidget);
    expect(find.text('Iogurte'), findsOneWidget);
    expect(canContinue(tester), isFalse);

    await tapText(tester, 'Está certo');
    expect(find.byType(PendingIngredients), findsNothing);
    expect(find.textContaining('por rever'), findsNothing);
    expect(find.text('Queijo'), findsOneWidget);
    expect(canContinue(tester), isTrue);
  });

  testWidgets('a double tap confirms only one ingredient', (tester) async {
    await openList(tester, [doubtfulCheese, doubtfulYoghurt]);
    final spot = tester.getCenter(find.bySemanticsLabel('Queijo está certo'));
    await tester.tapAt(spot);
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester
          .getRect(find.widgetWithText(FilledButton, 'Está certo'))
          .contains(spot),
      isTrue, // the next one is already under the finger
    );
    await tester.tapAt(spot);
    await tester.pump(PendingIngredients.pause);
    await tester.pumpAndSettle();
    expect(inGroup('Iogurte'), findsOneWidget);
    await tester.tapAt(spot);
    await tester.pumpAndSettle();
    expect(find.byType(PendingIngredients), findsNothing);
  });

  testWidgets('correcting a doubtful ingredient also settles it', (
    tester,
  ) async {
    await openList(tester, [eggs, doubtfulCheese]);
    await tapText(tester, 'Corrigir');
    await tester.enterText(find.byType(TextFormField).first, 'Tofu');
    await tapText(tester, 'Guardar');
    expect(find.text('Queijo'), findsNothing);
    expect(find.text('Tofu'), findsOneWidget);
    expect(find.text('Ovos'), findsOneWidget);
    expect(find.byType(PendingIngredients), findsNothing);
    expect(canContinue(tester), isTrue);
  });

  testWidgets('a doubtful ingredient can be removed', (tester) async {
    await openList(tester, [eggs, doubtfulCheese]);
    await tapText(tester, 'Corrigir');
    await tapText(tester, 'Remover');
    expect(find.text('Queijo'), findsNothing);
    expect(find.text('Ovos'), findsOneWidget);
    expect(canContinue(tester), isTrue);
  });

  testWidgets('rows below the group open the right ingredient', (tester) async {
    await openList(tester, [doubtfulCheese, eggs, rice]);
    await tapText(tester, 'Arroz');
    await tapText(tester, 'Remover');
    expect(find.text('Arroz'), findsNothing);
    expect(find.text('Ovos'), findsOneWidget);
    expect(find.text('Queijo'), findsOneWidget);
  });

  for (final (name, size) in [
    ('portrait', portrait),
    ('landscape', landscape),
    ('small phone', const Size(320, 568)),
    ('small phone on its side', const Size(568, 320)),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('only doubtful ingredients fit: $name, text x$scale', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await openList(tester, [doubtfulCheese, doubtfulYoghurt], size: size);
        for (final item in ['Queijo', 'Iogurte']) {
          final confirm = find.bySemanticsLabel('$item está certo');
          await tester.ensureVisible(confirm);
          await tester.pumpAndSettle();
          final correct = find.bySemanticsLabel('Corrigir $item');
          expect(
            tester.getTopLeft(correct).dy > tester.getBottomLeft(confirm).dy,
            scale == 2, // stacked, so that no word breaks in the middle
          );
          await tester.tap(confirm);
          await tester.pump(PendingIngredients.pause);
          await tester.pumpAndSettle();
        }
        await tapText(tester, 'Ver receitas');
        expect(find.byType(PendingIngredients), findsNothing);
        expect(find.byTooltip('Perfil'), findsOneWidget);
      });
    }
  }
}
