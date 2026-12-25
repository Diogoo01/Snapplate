import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'ingredients/ingredient_repository.dart';
import 'photo/photo_service.dart';
import 'recipes/recipe_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Default only since Android 15. Before that, the window background shows
  // behind the navigation bar and keeps the old colour when the theme changes.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'IBM Plex Sans',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  runApp(
    SnapplateApp(
      photoService: ImagePickerPhotoService(),
      ingredientService: const SampleIngredientService(),
      recipeService: const SampleRecipeService(),
    ),
  );
}
