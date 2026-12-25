import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snapplate/core/floating_nav.dart';
import 'package:snapplate/photo/photo_service.dart';

import 'app_driver.dart';
import 'fakes.dart';

const texts = [
  'Cozinha com o que tens',
  'Boa luz',
  'Porta aberta',
  'Nada tapado',
  'Tirar foto',
  'Escolher da galeria',
];

void expectOnScreen(WidgetTester tester, Finder finder, Size size) {
  final rect = tester.getRect(finder);
  final nav = tester.getRect(find.byType(FloatingNav));
  expect((Offset.zero & size).expandToInclude(rect), Offset.zero & size);
  expect(rect.overlaps(nav), isFalse);
}

final fridge = find.byIcon(Icons.kitchen_outlined);

void main() {
  setUpAll(loadAppFont);

  for (final (name, size) in [
    ('portrait', portrait),
    ('landscape', landscape),
    ('small phone', const Size(320, 568)),
    ('small phone on its side', const Size(568, 320)),
    ('tablet', const Size(800, 1200)),
  ]) {
    testWidgets('everything shows without scrolling: $name', (tester) async {
      await start(tester, size: size);
      for (final text in texts) {
        expectOnScreen(tester, find.text(text), size);
      }
      for (final scroll in tester.stateList<ScrollableState>(
        find.byType(Scrollable),
      )) {
        expect(scroll.position.maxScrollExtent, 0);
      }
    });
  }

  testWidgets('the fridge sits between the title and the tips', (tester) async {
    await start(tester);
    final rect = tester.getRect(find.byType(CircleAvatar));
    expect(rect.width, 150);
    expect(rect.center.dx, 180);
    expect(
      rect.top,
      greaterThan(tester.getRect(find.text('Cozinha com o que tens')).bottom),
    );
    expect(rect.bottom, lessThan(tester.getRect(find.text('Boa luz')).top));
  });

  for (final (name, size) in [
    ('portrait', portrait),
    ('landscape', landscape),
    ('small phone', const Size(320, 568)),
    ('small phone on its side', const Size(568, 320)),
  ]) {
    testWidgets('large text keeps the tips and the buttons: $name', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final photos = FakePhotoService();
      await start(tester, size: size, photos: photos);
      // One under the other, so that no word breaks in the middle.
      expect(
        tester.getRect(find.text('Porta aberta')).top,
        greaterThanOrEqualTo(tester.getRect(find.text('Boa luz')).bottom),
      );
      await tapText(tester, 'Escolher da galeria');
      expect(photos.source, PhotoSource.gallery);
    });
  }

  testWidgets('the fridge leaves when there is no room for it', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await start(tester, size: const Size(320, 568));
    expect(fridge, findsNothing);
  });

  for (final size in [
    portrait,
    landscape,
    const Size(320, 568),
    const Size(568, 320),
  ]) {
    for (final scale in [1.0, 1.15, 1.3, 1.5, 2.0]) {
      testWidgets('no word breaks in the middle: $size, text x$scale', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await start(tester, size: size);
        for (final text in texts) {
          final box = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.text(text),
              matching: find.byType(RichText),
            ),
          );
          expect(
            box.getMinIntrinsicWidth(double.infinity),
            lessThanOrEqualTo(box.constraints.maxWidth),
            reason: text,
          );
        }
      });

      testWidgets('a camera error is seen: $size, text x$scale', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await start(tester, size: size, photos: FakePhotoService(fails: true));
        for (var i = 0; i < 2; i++) {
          await tapText(tester, 'Tirar foto');
          final icon = find.byIcon(Icons.error_outline_rounded);
          expectOnScreen(tester, icon, size);
        }
      });
    }
  }

  testWidgets('a camera error shows above the tips', (tester) async {
    await start(
      tester,
      size: const Size(320, 568),
      photos: FakePhotoService(fails: true),
    );
    await tapText(tester, 'Tirar foto');
    final error = find.textContaining('Não foi possível abrir a câmara');
    expect(error, findsOneWidget);
    expect(
      tester.getRect(error).bottom,
      lessThan(tester.getRect(find.text('Boa luz')).top),
    );
  });

  testWidgets('screen readers hear what the tips are for', (tester) async {
    final handle = tester.ensureSemantics();
    await start(tester);
    expect(find.bySemanticsLabel('Para uma boa foto'), findsOneWidget);
    expect(find.bySemanticsLabel('Boa luz'), findsOneWidget);
    handle.dispose();
  });
}
