import 'package:flutter/material.dart';

import 'palette.dart';

/// Cores da paleta expostas ao widget tree. Nada de cor fixa nos widgets.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.border,
    required this.control,
    required this.text,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.success,
    required this.warning,
    required this.danger,
  });

  factory AppColors.from(DemoPalette p) => AppColors(
        bg: p.c('bg'),
        surface: p.c('surface'),
        surface2: p.c('surface2'),
        border: p.c('border'),
        control: p.c('control'),
        text: p.c('text'),
        muted: p.c('muted'),
        accent: p.c('accent'),
        onAccent: p.c('onAccent'),
        success: p.c('success'),
        warning: p.c('warning'),
        danger: p.c('danger'),
      );

  final Color bg;
  final Color surface;
  final Color surface2;
  final Color border;
  final Color control;
  final Color text;
  final Color muted;
  final Color accent;
  final Color onAccent;
  final Color success;
  final Color warning;
  final Color danger;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) => this;
}

extension AppColorsX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

ThemeData buildTheme(DemoPalette p) {
  final c = AppColors.from(p);
  final brightness = p.isDark ? Brightness.dark : Brightness.light;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.accent,
    onPrimary: c.onAccent,
    secondary: c.accent,
    onSecondary: c.onAccent,
    error: c.danger,
    onError: c.bg,
    surface: c.surface,
    onSurface: c.text,
    surfaceContainerHighest: c.surface2,
    outline: c.control,
    outlineVariant: c.border,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.bg,
    fontFamily: 'Montserrat',
    splashFactory: NoSplash.splashFactory,
    extensions: [c],
    textTheme: TextTheme(
      headlineSmall: TextStyle(color: c.text, fontSize: 22, fontWeight: FontWeight.w700, height: 1.2),
      titleMedium: TextStyle(color: c.text, fontSize: 16, fontWeight: FontWeight.w600),
      bodyLarge: TextStyle(color: c.text, fontSize: 15, height: 1.4),
      bodyMedium: TextStyle(color: c.text, fontSize: 14, height: 1.4),
      bodySmall: TextStyle(color: c.muted, fontSize: 12, height: 1.4),
      labelLarge: TextStyle(color: c.text, fontSize: 14, fontWeight: FontWeight.w600),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      labelStyle: TextStyle(color: c.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c.control),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c.control),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c.accent, width: 2),
      ),
    ),
  );
}
