import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'ingredients/ingredient_repository.dart';
import 'photo/photo_service.dart';
import 'recipes/recipe_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
