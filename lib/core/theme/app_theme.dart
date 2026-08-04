import 'package:flutter/material.dart';

import 'app_color_schemes.dart';
import 'app_motion.dart';
import 'app_shapes.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Builds the app's [ThemeData] from a Material 3 [ColorScheme].
///
/// Every colour below is pulled from the scheme — no literals — so the same
/// builder serves the seeded palette and a wallpaper-derived dynamic one.
abstract final class AppTheme {
  static ThemeData light([ColorScheme? scheme]) =>
      _build(scheme ?? AppColorSchemes.light);

  static ThemeData dark([ColorScheme? scheme]) =>
      _build(scheme ?? AppColorSchemes.dark);

  static ThemeData _build(ColorScheme scheme) {
    final ThemeData base = ThemeData(colorScheme: scheme);
    final TextTheme textTheme = AppTypography.tune(base.textTheme);

    return base.copyWith(
      textTheme: textTheme,
      scaffoldBackgroundColor: scheme.surface,
      pageTransitionsTheme: AppMotion.pageTransitions,

      appBarTheme: AppBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),

      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: AppShapes.cardBorder,
      ),

      listTileTheme: ListTileThemeData(
        shape: const RoundedRectangleBorder(borderRadius: AppShapes.large),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        iconColor: scheme.onSurfaceVariant,
      ),

      filledButtonTheme: FilledButtonThemeData(style: _buttonStyle(textTheme)),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: _buttonStyle(textTheme),
      ),
      textButtonTheme: TextButtonThemeData(style: _buttonStyle(textTheme)),

      chipTheme: ChipThemeData(
        shape: AppShapes.pillBorder,
        side: BorderSide.none,
        labelStyle: textTheme.labelLarge,
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.secondaryContainer,
        showCheckmark: true,
      ),

      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        space: AppSpacing.lg,
        thickness: 1,
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        showCloseIcon: true,
        insetPadding: const EdgeInsets.all(AppSpacing.lg),
        shape: const RoundedRectangleBorder(borderRadius: AppShapes.extraSmall),
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
      ),

      // The framework still ships the 2023 progress/slider look by default and
      // will flip to the 2024 one itself; the `year2023` opt-in flag is
      // deprecated, so shape is all we override here.
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        borderRadius: AppShapes.extraSmall,
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorShape: AppShapes.pillBorder,
        labelTextStyle: WidgetStatePropertyAll<TextStyle?>(
          textTheme.labelMedium,
        ),
      ),
    );
  }

  /// Buttons sit at 48dp minimum for a comfortable touch target and use the
  /// full-round shape the current Material 3 button spec calls for.
  static ButtonStyle _buttonStyle(TextTheme textTheme) => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll<Size>(Size(64, 48)),
    padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
      EdgeInsets.symmetric(horizontal: AppSpacing.xl),
    ),
    shape: const WidgetStatePropertyAll<OutlinedBorder>(AppShapes.pillBorder),
    textStyle: WidgetStatePropertyAll<TextStyle?>(textTheme.labelLarge),
    animationDuration: AppMotion.quick,
  );
}
