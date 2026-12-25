import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'app_driver.dart';

/// Without it, icons are drawn as empty boxes.
Future<void> loadIconFont() async {
  final font = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await font.load();
}

/// The images are the ones the CI draws. Other systems draw the edges of the
/// letters differently, so the comparison only runs on Linux.
void main() {
  setUpAll(() async {
    await loadAppFont();
    await loadIconFont();
  });

  // The taps that lead to each screen. One test per screen, so that one change
  // reports every screen it affects.
  const ingredients = ['Tirar foto'];
  const recipes = [...ingredients, 'Está certo', 'Ver receitas'];
  const screens = {
    'home': <String>[],
    'ingredients': ingredients,
    'recipes': recipes,
    'recipe': [...recipes, 'Omelete de queijo'],
  };

  for (final brightness in Brightness.values) {
    for (final MapEntry(key: screen, value: taps) in screens.entries) {
      final name = '${screen}_${brightness.name}';
      testWidgets('looks the same: $name', (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await start(tester);
        for (final text in taps) {
          await tapText(tester, text);
        }
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/$name.png'),
        );
      }, skip: !Platform.isLinux);
    }
  }
}
