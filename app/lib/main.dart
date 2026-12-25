import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'app.dart';
import 'ingredients/ingredient_repository.dart';
import 'photo/photo_service.dart';
import 'profile/profile_service.dart';
import 'recipes/recipe_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'IBM Plex Sans',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  final profileService = SharedPreferencesProfileService();
  final (profile, version) = await (profileService.load(), _version()).wait;
  runApp(
    SnapplateApp(
      photoService: ImagePickerPhotoService(),
      ingredientService: const SampleIngredientService(),
      recipeService: const SampleRecipeService(),
      profileService: profileService,
      profile: profile,
      version: version,
    ),
  );
}

Future<String> _version() async {
  try {
    return (await PackageInfo.fromPlatform()).version;
  } catch (_) {
    return ''; // only shown in the profile, not worth failing for
  }
}
