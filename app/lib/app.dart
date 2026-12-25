import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/adaptive_page.dart';
import 'core/app_theme.dart';
import 'core/floating_nav.dart';
import 'core/widgets.dart';
import 'ingredients/ingredient.dart';
import 'ingredients/ingredient_repository.dart';
import 'ingredients/ingredients_screen.dart';
import 'ingredients/ingredients_view_model.dart';
import 'photo/home_screen.dart';
import 'photo/photo_service.dart';
import 'photo/photo_view_model.dart';
import 'profile/profile.dart';
import 'profile/profile_screen.dart';
import 'profile/profile_service.dart';
import 'profile/profile_view_model.dart';
import 'recipes/recipe_repository.dart';
import 'recipes/recipes_screen.dart';
import 'recipes/recipes_view_model.dart';

/// Wires the dependencies (ADR-018). Tests pass their own services.
class SnapplateApp extends StatelessWidget {
  const SnapplateApp({
    super.key,
    required this.photoService,
    required this.ingredientService,
    required this.recipeService,
    required this.profileService,
    this.profile = const Profile(),
    this.version = '',
  });

  final PhotoService photoService;
  final IngredientService ingredientService;
  final RecipeService recipeService;
  final ProfileService profileService;

  /// Already loaded, so the first screen has the chosen theme.
  final Profile profile;
  final String version;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider(create: (_) => IngredientRepository(ingredientService)),
      ChangeNotifierProvider(create: (_) => PhotoViewModel(photoService)),
      ChangeNotifierProvider(
        create: (_) => RecipesViewModel(RecipeRepository(recipeService)),
      ),
      ChangeNotifierProvider(
        create: (_) => ProfileViewModel(profileService, profile),
      ),
    ],
    builder: (context, _) => MaterialApp(
      title: 'Snapplate',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: context.select((ProfileViewModel m) => m.profile.theme),
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: systemBars(Theme.of(context).brightness),
        child: child!,
      ),
      home: AppShell(version: version),
    ),
  );
}

/// The three tabs, the floating navigation and the photo flow.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.version});

  final String version;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  int _round = 0; // a new list of recipes starts at the top

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final photo = await context.read<PhotoViewModel>().recoverLost();
      if (photo != null) await _review(photo, recovered: true);
    });
  }

  Future<void> _pick(PhotoSource source) async {
    final model = context.read<PhotoViewModel>();
    final photo = await model.pick(source);
    if (photo != null) {
      await _review(photo);
    } else if (model.error != null && mounted) {
      setState(() => _tab = 0); // the message shows on the home tab
    }
  }

  Future<void> _review(Uint8List photo, {bool recovered = false}) async {
    if (!mounted) return;
    final ingredients = await Navigator.push<List<Ingredient>>(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (context) => IngredientsViewModel(
            context.read<IngredientRepository>(),
            photo,
            recovered: recovered,
          ),
          child: const IngredientsScreen(),
        ),
      ),
    );
    if (ingredients == null || !mounted) return;
    setState(() {
      _tab = 1;
      _round++;
    });
    await context.read<RecipesViewModel>().suggest(ingredients);
  }

  @override
  Widget build(BuildContext context) {
    final landscape = isLandscape(context);
    return Scaffold(
      // Nothing is typed here. A keyboard still closing from another page would
      // push the navigation up.
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          IndexedStack(
            index: _tab,
            sizing: StackFit.expand,
            children: [
              HomeScreen(key: const PageStorageKey('home'), onPick: _pick),
              RecipesScreen(
                key: PageStorageKey('recipes $_round'),
                onTakePhoto: () => _pick(PhotoSource.camera),
              ),
              MessagePage(
                resizeForKeyboard: false,
                child: ProfileScreen(
                  key: const PageStorageKey('profile'),
                  version: widget.version,
                ),
              ),
            ],
          ),
          SafeArea(
            maintainBottomViewPadding: true,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: landscape
                    ? Alignment.centerRight
                    : Alignment.bottomCenter,
                child: FloatingNav(
                  index: _tab,
                  vertical: landscape,
                  onSelect: (tab) => setState(() => _tab = tab),
                  onCamera: () => _pick(PhotoSource.camera),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
