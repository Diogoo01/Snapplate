import 'package:flutter/foundation.dart' show setEquals;
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

import 'profile.dart';

abstract interface class ProfileService {
  /// Never fails: a value that cannot be read comes back empty.
  Future<Profile> load();

  /// Writes only what changed since [previous], so a value that could not be
  /// read is not lost when the user changes another one.
  Future<void> save(Profile profile, {required Profile previous});
}

/// Keeps the profile on this phone only (ADR-024).
class SharedPreferencesProfileService implements ProfileService {
  final _preferences = SharedPreferencesAsync();

  static const _name = 'profile.name';
  static const _restrictions = 'profile.restrictions';
  static const _theme = 'profile.theme';

  @override
  Future<Profile> load() async {
    final name = await _read(() => _preferences.getString(_name));
    final chosen = await _read(() => _preferences.getStringList(_restrictions));
    final theme = await _read(() => _preferences.getString(_theme));
    return Profile(
      name: name ?? '',
      restrictions: {
        for (final item in Restriction.values)
          if (chosen?.contains(item.name) ?? false) item,
      },
      theme: ThemeMode.values.asNameMap()[theme] ?? ThemeMode.system,
    );
  }

  Future<T?> _read<T>(Future<T?> Function() get) async {
    try {
      return await get();
    } catch (_) {
      return null; // the app has to open even with damaged data
    }
  }

  @override
  Future<void> save(Profile profile, {required Profile previous}) async {
    if (profile.name != previous.name) {
      await _preferences.setString(_name, profile.name);
    }
    if (!setEquals(profile.restrictions, previous.restrictions)) {
      await _preferences.setStringList(_restrictions, [
        for (final item in profile.restrictions) item.name,
      ]);
    }
    if (profile.theme != previous.theme) {
      await _preferences.setString(_theme, profile.theme.name);
    }
  }
}
