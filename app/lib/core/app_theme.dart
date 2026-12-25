import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The whole palette. Change a colour here and it changes everywhere.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.line,
    required this.nav,
    required this.navMuted,
    required this.navActive,
    required this.danger,
  });

  static const light = AppColors(
    background: Color(0xFFF5F2EB),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF282624),
    muted: Color(0xFF6B665E),
    line: Color(0xFFE8E3D7),
    nav: Color(0xFFFFFFFF),
    navMuted: Color(0xFF6B665E),
    navActive: Color(0xFFB8531A), // the accent is too pale on white
    danger: Color(0xFFB3261E),
  );

  static const dark = AppColors(
    background: Color(0xFF1B1917),
    surface: Color(0xFF292623),
    ink: Color(0xFFF4F0E8),
    muted: Color(0xFFADA69B),
    line: Color(0xFF423D37),
    nav: Color(0xFF3A3632),
    navMuted: Color(0xFFC2BBB0),
    navActive: accent,
    danger: Color(0xFFFF8A80),
  );

  /// The single accent. White on it is hard to read, so text uses [onAccent].
  static const accent = Color(0xFFFC8C55);
  static const onAccent = Color(0xFF282624);
  static const navShadow = Color(0x80282624);

  final Color background;
  final Color surface;
  final Color ink;
  final Color muted;
  final Color line;
  final Color nav;
  final Color navMuted;
  final Color navActive;
  final Color danger;

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? ink,
    Color? muted,
    Color? line,
    Color? nav,
    Color? navMuted,
    Color? navActive,
    Color? danger,
  }) => AppColors(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    ink: ink ?? this.ink,
    muted: muted ?? this.muted,
    line: line ?? this.line,
    nav: nav ?? this.nav,
    navMuted: navMuted ?? this.navMuted,
    navActive: navActive ?? this.navActive,
    danger: danger ?? this.danger,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      line: Color.lerp(line, other.line, t)!,
      nav: Color.lerp(nav, other.nav, t)!,
      navMuted: Color.lerp(navMuted, other.navMuted, t)!,
      navActive: Color.lerp(navActive, other.navActive, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
}

ThemeData buildTheme(Brightness brightness) {
  final colors = brightness == Brightness.light
      ? AppColors.light
      : AppColors.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.accent,
        brightness: brightness,
      ).copyWith(
        primary: colors.ink,
        onPrimary: colors.background,
        secondary: AppColors.accent,
        onSecondary: AppColors.onAccent,
        surface: colors.background,
        onSurface: colors.ink,
        onSurfaceVariant: colors.muted,
        outline: colors.muted,
        outlineVariant: colors.line,
      );
  TextStyle style(double size, FontWeight weight, double height, [Color? c]) =>
      TextStyle(
        fontFamily: 'IBM Plex Sans',
        fontSize: size,
        fontWeight: weight,
        height: height,
        color: c ?? colors.ink,
      );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  final label = style(16, FontWeight.w500, 1.25);
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.background,
    fontFamily: 'IBM Plex Sans',
    extensions: [colors],
    textTheme: TextTheme(
      displaySmall: style(44, FontWeight.w500, 1),
      headlineMedium: style(28, FontWeight.w500, 1.2),
      titleMedium: style(18, FontWeight.w500, 1.3),
      bodyLarge: style(16, FontWeight.w400, 1.5),
      bodyMedium: style(14, FontWeight.w400, 1.4, colors.muted),
      labelLarge: label,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: colors.ink,
        foregroundColor: colors.background,
        minimumSize: const Size.fromHeight(56),
        shape: shape,
        textStyle: label,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colors.ink,
        minimumSize: const Size(48, 52),
        shape: shape,
        textStyle: label.copyWith(fontWeight: FontWeight.w400),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.background,
      constraints: const BoxConstraints(maxWidth: 560),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colors.ink,
      contentTextStyle: style(16, FontWeight.w400, 1.25, colors.background),
      shape: shape,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surface,
      labelStyle: style(16, FontWeight.w400, 1.25, colors.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.line),
      ),
    ),
  );
}

/// Status and navigation bar icons that stay readable on the app background.
SystemUiOverlayStyle systemBars(Brightness brightness) =>
    (brightness == Brightness.light
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light)
        .copyWith(
          statusBarColor: const Color(0x00000000),
          // Not transparent: before Android 15 the window background would show,
          // and it keeps the old colour when the theme changes.
          systemNavigationBarColor: brightness == Brightness.light
              ? AppColors.light.background
              : AppColors.dark.background,
          // Android's own scrim keeps the old colour when the theme changes.
          systemNavigationBarContrastEnforced: false,
          // SystemUiOverlayStyle.dark leaves these light.
          // Shortcut: they stay grey if the theme turns dark while the app is open;
          // revisit when Flutter updates them without a restart.
          systemNavigationBarIconBrightness: brightness == Brightness.light
              ? Brightness.dark
              : Brightness.light,
        );
