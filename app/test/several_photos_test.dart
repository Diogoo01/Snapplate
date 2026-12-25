import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snapplate/ingredients/ingredient.dart';
import 'package:snapplate/ingredients/ingredient_repository.dart';
import 'package:snapplate/ingredients/ingredients_view_model.dart';
import 'package:snapplate/ingredients/pending_ingredients.dart';
import 'package:snapplate/photo/photo_service.dart';

import 'app_driver.dart';
import 'fakes.dart';

const milk = Ingredient(name: 'Leite', amount: 1, unit: 'l');
const tuna = Ingredient(name: 'Atum', amount: 2, unit: 'embalagem');

/// One answer per photo. Null fails; without answers left it never finishes.
class _Answers implements IngredientService {
  _Answers(this.answers);

  final List<List<Ingredient>?> answers;
  final last = Completer<List<Ingredient>>();
  int calls = 0;

  @override
  Future<List<Ingredient>> identify(Uint8List photo) async {
    if (calls >= answers.length) {
      calls++;
      return last.future;
    }
    return answers[calls++] ?? (throw Exception('busy'));
  }
}

Future<IngredientsViewModel> model(List<List<Ingredient>?> answers) async {
  final model = IngredientsViewModel(
    IngredientRepository(_Answers(answers)),
    testPhoto,
  );
  await pumpEventQueue();
  return model;
}

Future<void> another(WidgetTester tester, [String from = 'Tirar foto']) async {
  await tapText(tester, 'Outra foto');
  await tester.tap(find.text(from).last);
  await tester.pumpAndSettle();
}

bool canContinue(WidgetTester tester) => tester
    .widget<FilledButton>(find.widgetWithText(FilledButton, 'Ver receitas'))
    .enabled;

void main() {
  setUpAll(loadAppFont);

  group('the list', () {
    test('grows, and a repeated ingredient stays once, to review', () async {
      final list = await model([
        [eggs, milk],
        [tuna, const Ingredient(name: ' leite', amount: 2, unit: 'l')],
      ]);
      await list.addPhoto(testPhoto);
      expect(list.items.map((i) => i.name), ['Ovos', 'Leite', 'Atum']);
      expect(list.pending.single.$1, 1);
      expect(list.pending.single.$2.repeated, isTrue);
      expect(list.pending.single.$2.amount, 1); // does not add up
      expect(list.canContinue, isFalse);

      list.confirm(1);
      expect(list.canContinue, isTrue);
      expect(list.items[1].repeated, isFalse);
    });

    test('keeps what the user corrected, added and removed', () async {
      final list = await model([
        [eggs, milk],
        [milk, tuna],
      ]);
      list
        ..remove(0)
        ..replace(0, milk.confirmed(amount: 3))
        ..add(rice);
      await list.addPhoto(testPhoto);
      expect(list.items.map((i) => i.name), ['Leite', 'Arroz', 'Atum']);
      expect(list.items.first.amount, 3);
    });

    test(
      'two of the same in one photo are not "more than one photo"',
      () async {
        final list = await model([
          [eggs],
          [milk, milk],
        ]);
        await list.addPhoto(testPhoto);
        expect(list.pending, isEmpty);
        expect(list.items.length, 3);
      },
    );

    test('stops at five photos', () async {
      final list = await model([
        for (var i = 0; i < 6; i++) [eggs],
      ]);
      for (var i = 0; i < 6; i++) {
        await list.addPhoto(testPhoto);
      }
      expect(list.photos.length, 5);
      expect(list.isFull, isTrue);
    });

    test(
      'a failed photo gives its place to the next, even the fifth',
      () async {
        final list = await model([
          [eggs],
          [eggs],
          [eggs],
          [eggs],
          null,
          [tuna],
        ]);
        for (var i = 0; i < 4; i++) {
          await list.addPhoto(testPhoto);
        }
        expect(list.lastPhoto, PhotoStatus.failed);
        expect(list.canAddPhoto, isTrue);
        await list.addPhoto(testPhoto);
        expect(list.photos.length, 5);
        expect(list.isFull, isTrue);
        expect(list.items.last.name, 'Atum');
      },
    );

    test('reads one photo at a time and survives being closed', () async {
      final service = _Answers([
        [eggs],
      ]);
      final list = IngredientsViewModel(
        IngredientRepository(service),
        testPhoto,
      );
      await pumpEventQueue();
      final reading = list.addPhoto(testPhoto);
      await list.addPhoto(testPhoto);
      expect(list.photos.length, 2);
      expect(list.canContinue, isFalse);
      list.dispose();
      service.last.complete([tuna]);
      await reading;
    });
  });

  testWidgets('another photo joins the list, from the camera or the gallery', (
    tester,
  ) async {
    final photos = FakePhotoService();
    await start(tester, photos: photos);
    await tapText(tester, 'Tirar foto');
    await tapText(tester, 'Está certo');
    await another(tester, 'Escolher da galeria');
    expect(photos.source, PhotoSource.gallery);
    expect(find.text('8 ingredientes'), findsOneWidget);
    expect(find.text('Apareceu em mais do que uma foto.'), findsOneWidget);
    expect(find.text('Leite'), findsOneWidget);
    expect(canContinue(tester), isFalse);
    await tapText(tester, 'Está certo');
    await tapText(tester, 'Ver receitas');
    expect(find.text('Escolhe o que vais cozinhar'), findsOneWidget);
  });

  testWidgets('each one says its reason when they are different', (
    tester,
  ) async {
    await start(
      tester,
      ingredients: _Answers([
        [milk, doubtfulCheese],
        [milk],
      ]),
    );
    await tapText(tester, 'Tirar foto');
    await another(tester);
    expect(find.text('Confirma estes ingredientes'), findsOneWidget);
    expect(find.text('Apareceu em mais do que uma foto.'), findsOneWidget);
    expect(find.text('Não o conseguimos ver bem na foto.'), findsOneWidget);
  });

  testWidgets('the list can be edited while a new photo is read', (
    tester,
  ) async {
    final service = _Answers([
      [eggs, milk],
    ]);
    await start(tester, ingredients: service);
    await tapText(tester, 'Tirar foto');
    await tapText(tester, 'Outra foto');
    await tester.tap(find.text('Tirar foto').last);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1)); // the spinner never settles
    expect(find.text('A procurar ingredientes na nova foto'), findsOneWidget);
    expect(canContinue(tester), isFalse);

    await tester.tap(find.text('Leite'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    service.last.complete([milk, tuna]); // arrives with the form open
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), '3');
    await tapText(tester, 'Guardar');
    expect(find.text('3 l'), findsOneWidget);
    expect(find.text('Atum'), findsOneWidget);
    expect(find.byType(PendingIngredients), findsNothing);
    expect(canContinue(tester), isTrue);
  });

  testWidgets('a photo that fails keeps the list and can be retried', (
    tester,
  ) async {
    await start(
      tester,
      ingredients: _Answers([
        [eggs],
        null,
        [tuna],
      ]),
    );
    await tapText(tester, 'Tirar foto');
    await another(tester);
    final message = find.text(
      'Não foi possível ler a foto. A tua lista não se perdeu.',
    );
    expect(tester.getSemantics(message), isSemantics(isLiveRegion: true));
    expect(find.text('Ovos'), findsOneWidget);
    expect(canContinue(tester), isTrue); // without that photo
    await tapText(tester, 'Tentar outra vez');
    expect(message, findsNothing);
    expect(find.text('Atum'), findsOneWidget);
    expect(find.text('2 ingredientes'), findsOneWidget);
  });

  testWidgets('a photo that arrives does not move a button under the finger', (
    tester,
  ) async {
    final service = _Answers([
      [milk, doubtfulCheese],
    ]);
    await start(tester, ingredients: service);
    await tapText(tester, 'Tirar foto');
    await tapText(tester, 'Outra foto');
    await tester.tap(find.text('Tirar foto').last);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    service.last.complete([milk]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final confirm = find.bySemanticsLabel('Leite está certo');
    await tester.tap(confirm);
    await tester.pump(PendingIngredients.pause);
    await tester.pumpAndSettle();
    expect(confirm, findsOneWidget); // nobody had time to read it
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(confirm, findsNothing);
  });

  testWidgets('screen readers hear the new count', (tester) async {
    await start(tester);
    await tapText(tester, 'Tirar foto');
    await another(tester);
    expect(
      tester.getSemantics(find.text('8 ingredientes')),
      isSemantics(isLiveRegion: true),
    );
  });

  testWidgets('says when a photo brings nothing', (tester) async {
    await start(
      tester,
      ingredients: _Answers([
        [eggs],
        [],
      ]),
    );
    await tapText(tester, 'Tirar foto');
    await another(tester);
    expect(
      find.text('Não encontrámos ingredientes na última foto.'),
      findsOneWidget,
    );
    expect(canContinue(tester), isTrue);
  });

  testWidgets('a camera error shows here and not later on the home tab', (
    tester,
  ) async {
    final photos = FakePhotoService();
    await start(
      tester,
      photos: photos,
      ingredients: _Answers([
        [eggs],
        [tuna],
      ]),
    );
    await tapText(tester, 'Tirar foto');
    photos.fails = true;
    await another(tester);
    final error = find.textContaining('Não foi possível abrir a câmara');
    expect(error, findsOneWidget);
    expect(find.text('Ovos'), findsOneWidget);
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.text('Cozinha com o que tens'), findsOneWidget);
    expect(error, findsNothing);
  });

  testWidgets('a camera error leaves once a photo is taken', (tester) async {
    final photos = FakePhotoService();
    await start(
      tester,
      photos: photos,
      ingredients: _Answers([
        [eggs],
        null,
        [tuna],
      ]),
    );
    await tapText(tester, 'Tirar foto');
    await another(tester); // not read
    photos.fails = true;
    await another(tester);
    final error = find.textContaining('Não foi possível abrir a câmara');
    expect(error, findsOneWidget);
    expect(find.text('Tentar outra vez'), findsNothing);
    photos.fails = false;
    await another(tester);
    expect(error, findsNothing);
    expect(find.text('Atum'), findsOneWidget);
  });

  testWidgets('closing the choice changes nothing', (tester) async {
    await start(
      tester,
      ingredients: _Answers([
        [eggs],
      ]),
    );
    await tapText(tester, 'Tirar foto');
    await tapText(tester, 'Outra foto');
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('1 ingrediente'), findsOneWidget);
    expect(find.bySemanticsLabel('Foto 2'), findsNothing);
  });

  for (final (name, size) in [
    ('portrait', portrait),
    ('landscape', landscape),
    ('small phone', const Size(320, 568)),
    ('small phone on its side', const Size(568, 320)),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('a failed photo is seen: $name, text x$scale', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await start(
          tester,
          size: size,
          ingredients: _Answers([
            [eggs, milk, rice],
            null,
          ]),
        );
        await tapText(tester, 'Tirar foto');
        await another(tester);
        // Tapping fails if it is off screen or under the footer.
        await tester.tap(find.text('Tentar outra vez'), warnIfMissed: true);
        await tester.pump();
        expect(
          find.text('A procurar ingredientes na nova foto'),
          findsOneWidget,
        );
      });

      testWidgets('five photos fit: $name, text x$scale', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await start(tester, size: size);
        await tapText(tester, 'Tirar foto');
        for (var i = 0; i < 4; i++) {
          await another(tester);
        }
        expect(find.bySemanticsLabel('Foto 5'), findsOneWidget);
        expect(find.text('Outra foto'), findsNothing);
        expect(
          find.text('Já tens 5 fotos. O que faltar, adiciona à mão.'),
          findsOneWidget,
        );
        expect(find.text('8 ingredientes'), findsOneWidget);
      });
    }
  }
}
