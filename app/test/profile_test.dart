import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:snapplate/core/app_theme.dart';
import 'package:snapplate/core/floating_nav.dart';
import 'package:snapplate/profile/profile.dart';
import 'package:snapplate/profile/profile_service.dart';
import 'package:snapplate/profile/profile_view_model.dart';

import 'app_driver.dart';
import 'fakes.dart';

Future<void> openProfile(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Perfil'));
  await tester.pumpAndSettle();
}

Color background(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(FloatingNav))).scaffoldBackgroundColor;

void main() {
  setUpAll(loadAppFont);

  group('storage', () {
    setUp(
      () => SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty(),
    );

    test('a new phone starts with an empty profile', () async {
      final profile = await SharedPreferencesProfileService().load();
      expect(profile.name, isEmpty);
      expect(profile.restrictions, isEmpty);
      expect(profile.theme, ThemeMode.system);
    });

    test('everything survives closing the app', () async {
      await SharedPreferencesProfileService().save(
        const Profile(
          name: 'Ana',
          restrictions: {Restriction.vegan, Restriction.gluten},
          theme: ThemeMode.dark,
        ),
        previous: const Profile(),
      );
      final profile = await SharedPreferencesProfileService().load();
      expect(profile.name, 'Ana');
      expect(profile.restrictions, {Restriction.vegan, Restriction.gluten});
      expect(profile.theme, ThemeMode.dark);
    });

    test('values from another version are ignored', () async {
      final preferences = SharedPreferencesAsync();
      await preferences.setString('profile.name', 'Ana');
      await preferences.setStringList('profile.restrictions', ['old', 'eggs']);
      await preferences.setString('profile.theme', 'sepia');
      final profile = await SharedPreferencesProfileService().load();
      expect(profile.name, 'Ana');
      expect(profile.restrictions, {Restriction.eggs});
      expect(profile.theme, ThemeMode.system);
    });

    test('one damaged value does not lose the others', () async {
      final preferences = SharedPreferencesAsync();
      await preferences.setInt('profile.name', 3);
      await preferences.setStringList('profile.restrictions', ['eggs']);
      await preferences.setString('profile.theme', 'dark');
      final profile = await SharedPreferencesProfileService().load();
      expect(profile.name, isEmpty);
      expect(profile.restrictions, {Restriction.eggs});
      expect(profile.theme, ThemeMode.dark);
    });

    test('saving writes only what changed', () async {
      final preferences = SharedPreferencesAsync();
      // Something the app could not read when it opened.
      await preferences.setStringList('profile.restrictions', ['eggs']);
      await SharedPreferencesProfileService().save(
        const Profile(theme: ThemeMode.light),
        previous: const Profile(),
      );
      expect(await preferences.getKeys(), {
        'profile.restrictions',
        'profile.theme',
      });
      expect(await preferences.getStringList('profile.restrictions'), ['eggs']);
    });

    // Renaming a value would silently lose what people chose.
    test('the stored names do not change', () {
      expect(
        [for (final item in Restriction.values) item.name],
        [
          'vegetarian',
          'vegan',
          'gluten',
          'lactose',
          'eggs',
          'fish',
          'shellfish',
          'soy',
          'peanuts',
          'nuts',
        ],
      );
    });
  });

  test('vegetarian and vegan replace each other, the rest adds up', () {
    var chosen = toggleRestriction({}, Restriction.vegetarian);
    chosen = toggleRestriction(chosen, Restriction.gluten);
    chosen = toggleRestriction(chosen, Restriction.vegan);
    expect(chosen, {Restriction.gluten, Restriction.vegan});
    chosen = toggleRestriction(chosen, Restriction.vegetarian);
    expect(chosen, {Restriction.gluten, Restriction.vegetarian});
    chosen = toggleRestriction(chosen, Restriction.gluten);
    expect(chosen, {Restriction.vegetarian});
  });

  test('a failed save keeps the previous profile', () async {
    final service = FakeProfileService()..fails = true;
    final model = ProfileViewModel(service, const Profile(name: 'Ana'));
    expect(await model.update((p) => p.copyWith(name: 'Rui')), isFalse);
    expect(model.profile.name, 'Ana');
  });

  for (final (name, size) in [
    ('portrait', portrait),
    ('landscape', landscape),
    ('small phone', const Size(320, 568)),
    ('small phone on its side', const Size(568, 320)),
    ('tablet', const Size(800, 1280)),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('profile screens fit: $name, text x$scale', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final service = FakeProfileService();
        await start(tester, size: size, profile: service);
        await openProfile(tester);

        await tapText(tester, 'Adiciona o teu nome');
        await tester.enterText(
          find.byType(TextField),
          'Maria Francisca de Vasconcelos e Albuquerque',
        );
        await tapText(tester, 'Guardar');
        expect(service.saved.name, 'Maria Francisca de Vasconcelos e Albuque');

        await tapText(tester, 'Restrições');
        await tapText(tester, 'Frutos secos');
        await tapText(tester, 'Guardar');
        expect(service.saved.restrictions, {Restriction.nuts});

        await tapText(tester, 'Tema');
        await tapText(tester, 'Escuro');
        expect(service.saved.theme, ThemeMode.dark);

        // The last button is not hidden behind the navigation.
        await tapText(tester, 'Terminar sessão');
        expect(find.text('Disponível em breve'), findsOneWidget);
        expect(
          tester
              .getRect(find.widgetWithText(OutlinedButton, 'Terminar sessão'))
              .overlaps(tester.getRect(find.byType(FloatingNav))),
          isFalse,
        );
      });
    }
  }

  for (final size in [portrait, landscape]) {
    testWidgets('the message does not cover the navigation: $size', (
      tester,
    ) async {
      await start(tester, size: size);
      tester.view.padding = const FakeViewPadding(bottom: 24);
      tester.view.viewPadding = const FakeViewPadding(bottom: 24);
      await openProfile(tester);
      await tapText(tester, 'Terminar sessão');
      final message = tester.getRect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.byType(Material),
        ),
      );
      final nav = tester.getRect(find.byType(FloatingNav));
      expect(message.overlaps(nav), isFalse, reason: '$message over $nav');
    });
  }

  testWidgets('shows what was saved and the version', (tester) async {
    await start(
      tester,
      profile: FakeProfileService(
        const Profile(
          name: 'Ana',
          restrictions: {Restriction.vegan, Restriction.soy},
          theme: ThemeMode.light,
        ),
      ),
    );
    await openProfile(tester);
    for (final text in [
      'Ana',
      'A',
      '2',
      'Claro',
      'Português',
      'Versão 1.2.3',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    await tapText(tester, 'Restrições');
    FilterChip chip(String label) =>
        tester.widget(find.widgetWithText(FilterChip, label));
    expect(chip('Vegano').selected, isTrue);
    expect(chip('Soja').selected, isTrue);
    expect(chip('Glúten').selected, isFalse);
  });

  testWidgets('going back without saving changes nothing', (tester) async {
    final service = FakeProfileService();
    await start(tester, profile: service);
    await openProfile(tester);
    await tapText(tester, 'Restrições');
    await tapText(tester, 'Ovos');
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma'), findsOneWidget);
    expect(service.saves, 0);
  });

  testWidgets('the chosen theme wins over the phone, at once', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await start(tester);
    await openProfile(tester);
    expect(background(tester), AppColors.dark.background);
    await tapText(tester, 'Tema');
    await tapText(tester, 'Claro');
    expect(background(tester), AppColors.light.background);
    await tapText(tester, 'Tema');
    await tester.tap(find.text('Automático').last);
    await tester.pumpAndSettle();
    expect(background(tester), AppColors.dark.background);
  });

  testWidgets('opens with the saved theme', (tester) async {
    await start(
      tester,
      profile: FakeProfileService(const Profile(theme: ThemeMode.dark)),
    );
    expect(background(tester), AppColors.dark.background);
  });

  testWidgets('says when it could not save, and lets you retry', (
    tester,
  ) async {
    final service = FakeProfileService()..fails = true;
    await start(tester, profile: service);
    await openProfile(tester);
    await tapText(tester, 'Adiciona o teu nome');
    await tester.enterText(find.byType(TextField), ' Ana ');
    await tapText(tester, 'Guardar');
    expect(find.textContaining('Não foi possível guardar'), findsOneWidget);
    service.fails = false;
    await tapText(tester, 'Guardar');
    expect(service.saved.name, 'Ana');
    expect(find.text('Terminar sessão'), findsOneWidget);
  });

  testWidgets('messages do not follow to another page', (tester) async {
    final service = FakeProfileService();
    await start(tester, profile: service);
    await openProfile(tester);
    await tapText(tester, 'Terminar sessão');
    expect(find.text('Disponível em breve').hitTestable(), findsOneWidget);
    await tapText(tester, 'Restrições');
    expect(find.text('Disponível em breve'), findsNothing);

    service.fails = true;
    await tapText(tester, 'Guardar');
    expect(find.textContaining('Não foi possível guardar'), findsOneWidget);
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Não foi possível guardar'), findsNothing);
  });

  testWidgets('going back while saving closes only one page', (tester) async {
    final service = FakeProfileService()..slow = Completer();
    await start(tester, profile: service);
    await openProfile(tester);
    await tapText(tester, 'Restrições');
    await tester.tap(find.text('Guardar'));
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pump();
    service.slow!.complete(); // the page is still leaving the screen
    await tester.pumpAndSettle();
    expect(find.text('Terminar sessão'), findsOneWidget);
  });

  testWidgets('the keyboard does not hide the save button', (tester) async {
    final service = FakeProfileService();
    await start(tester, size: const Size(568, 320), profile: service);
    await openProfile(tester);
    await tapText(tester, 'Adiciona o teu nome');
    tester.view.viewInsets = const FakeViewPadding(bottom: 180);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Ana');
    await tester.pumpAndSettle(); // the field scrolls to the cursor
    await tapText(tester, 'Guardar');
    expect(service.saved.name, 'Ana');
  });

  testWidgets('the closing keyboard does not move the navigation', (
    tester,
  ) async {
    await start(tester);
    tester.view.padding = const FakeViewPadding(top: 40, bottom: 24);
    tester.view.viewPadding = const FakeViewPadding(top: 40, bottom: 24);
    await openProfile(tester);
    Rect nav() => tester.getRect(find.byType(FloatingNav));
    final before = nav();
    await tapText(tester, 'Adiciona o teu nome');
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    tester.view.padding = const FakeViewPadding(top: 40);
    await tester.pumpAndSettle();
    await tapText(tester, 'Guardar'); // back in the profile, keyboard still up
    expect(find.text('Terminar sessão'), findsOneWidget);
    expect(nav(), before);
  });

  testWidgets('on its side, the whole profile fits without scrolling', (
    tester,
  ) async {
    await start(tester, size: const Size(800, 360));
    tester.view.padding = const FakeViewPadding(top: 40, bottom: 24);
    tester.view.viewPadding = const FakeViewPadding(top: 40, bottom: 24);
    await openProfile(tester);
    for (final item in [
      find.byType(OutlinedButton),
      find.text('Sobre'),
      find.text('Editar dados pessoais'),
    ]) {
      expect(tester.getRect(item).bottom, lessThanOrEqualTo(360 - 24 - 8));
    }
  });

  testWidgets('tapping save twice closes only one page', (tester) async {
    await start(tester);
    await openProfile(tester);
    await tapText(tester, 'Restrições');
    await tester.tap(find.text('Guardar'));
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Terminar sessão'), findsOneWidget);
  });

  testWidgets('turning the phone keeps what is not saved yet', (tester) async {
    await start(tester);
    await openProfile(tester);
    await tapText(tester, 'Restrições');
    await tapText(tester, 'Peixe');
    tester.view.physicalSize = landscape;
    await tester.pumpAndSettle();
    await tapText(tester, 'Guardar');
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('screen readers hear each row as one button', (tester) async {
    await start(tester);
    await openProfile(tester);
    expect(
      tester.getSemantics(find.text('Restrições')),
      isSemantics(label: 'Restrições\nNenhuma', isButton: true),
    );
    expect(
      tester.getSemantics(find.text('Idioma')),
      isSemantics(label: 'Idioma\nPortuguês', isButton: false),
    );
    await tapText(tester, 'Tema');
    expect(
      tester.getSemantics(find.text('Automático').last),
      isSemantics(isSelected: true, isButton: true),
    );
  });
}
