import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Thème "Boudoir sombre".
/// Titres : Cormorant Garamond serif italique léger, letter-spacing généreux.
/// Corps & UI : Inter sans-serif.
/// Boutons : MAJUSCULES, letter-spacing 2.
class AppTheme {
  AppTheme._();

  /// Police serif italique pour les titres et l'emphase intime.
  static TextStyle serif({
    double size = 28,
    FontWeight weight = FontWeight.w300,
    FontStyle style = FontStyle.italic,
    Color color = AppColors.textPrimary,
    double letterSpacing = 1.5,
  }) =>
      GoogleFonts.cormorantGaramond(
        fontSize: size,
        fontWeight: weight,
        fontStyle: style,
        color: color,
        letterSpacing: letterSpacing,
      );

  /// Label de bouton : Inter MAJUSCULES, letter-spacing 2.
  static TextStyle buttonLabel({
    double size = 13,
    Color color = AppColors.textPrimary,
    FontWeight weight = FontWeight.w500,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: 2,
      );

  /// Alias historique conservé pour compat (anciens appels `headlineFont`).
  static TextStyle headlineFont({
    double size = 28,
    FontWeight weight = FontWeight.w300,
    Color color = AppColors.textPrimary,
    double? letterSpacing,
  }) =>
      serif(
        size: size,
        weight: weight,
        color: color,
        letterSpacing: letterSpacing ?? 1.5,
      );

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    final body = GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    TextStyle s({
      required double size,
      FontWeight weight = FontWeight.w300,
      Color color = AppColors.textPrimary,
      double letterSpacing = 1.5,
    }) =>
        serif(
          size: size,
          weight: weight,
          color: color,
          letterSpacing: letterSpacing,
        );

    final textTheme = body.copyWith(
      displayLarge: s(size: 48, letterSpacing: 4),
      displayMedium: s(size: 38, letterSpacing: 3),
      displaySmall: s(size: 30, letterSpacing: 2.5),
      headlineLarge: s(size: 28, letterSpacing: 2),
      headlineMedium: s(size: 24, letterSpacing: 2),
      headlineSmall: s(size: 20, letterSpacing: 2),
      titleLarge: s(size: 22, letterSpacing: 2),
      titleMedium: body.titleMedium?.copyWith(
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
      ),
      labelLarge: buttonLabel(),
      bodyLarge: body.bodyLarge?.copyWith(
        height: 1.5,
        letterSpacing: 0.2,
      ),
      bodyMedium: body.bodyMedium?.copyWith(
        height: 1.5,
        letterSpacing: 0.2,
      ),
    );

    OutlinedBorder pill(double r) =>
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bgBase,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.goldPrimary,
        onPrimary: AppColors.bgBase,
        secondary: AppColors.bloodRed,
        onSecondary: AppColors.textPrimary,
        tertiary: AppColors.goldHighlight,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        surfaceContainerHighest: AppColors.surfaceElev,
        error: AppColors.bloodRed,
      ),
      textTheme: textTheme,
      iconTheme: const IconThemeData(color: AppColors.goldPrimary),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: s(size: 22, letterSpacing: 3),
        iconTheme: const IconThemeData(color: AppColors.goldPrimary),
      ),
      cardTheme: CardThemeData(
        color: AppColors.glassFill,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          side: const BorderSide(color: AppColors.glassBorder, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.goldPrimary,
          foregroundColor: AppColors.bgBase,
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: pill(AppRadii.sm),
          textStyle: buttonLabel(color: AppColors.bgBase, weight: FontWeight.w600),
          elevation: 0,
          shadowColor: Colors.transparent,
        ).copyWith(
          overlayColor: WidgetStatePropertyAll(
            AppColors.goldHighlight.withValues(alpha: 0.18),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.bloodRed,
          foregroundColor: AppColors.textPrimary,
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: pill(AppRadii.sm),
          textStyle: buttonLabel(weight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.goldPrimary,
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: pill(AppRadii.sm),
          side: const BorderSide(color: AppColors.glassBorder, width: 1),
          textStyle: buttonLabel(color: AppColors.goldPrimary),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.goldHighlight,
          textStyle: buttonLabel(color: AppColors.goldHighlight),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.goldPrimary,
          backgroundColor: AppColors.glassFill,
          shape: pill(AppRadii.sm),
          side: const BorderSide(color: AppColors.glassBorder, width: 0.8),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.goldPrimary,
        foregroundColor: AppColors.bgBase,
        elevation: 0,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.glassFill,
        selectedColor: AppColors.goldPrimary,
        labelStyle: buttonLabel(size: 11),
        secondaryLabelStyle:
            buttonLabel(size: 11, color: AppColors.bgBase, weight: FontWeight.w600),
        side: const BorderSide(color: AppColors.glassBorder),
        shape: pill(AppRadii.sm),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.glassFill,
        labelStyle: GoogleFonts.inter(
          color: AppColors.textSecondary,
          letterSpacing: 1.2,
          fontSize: 13,
        ),
        hintStyle: GoogleFonts.inter(
          color: AppColors.textMuted,
          letterSpacing: 0.5,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
          borderSide: const BorderSide(color: AppColors.glassBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
          borderSide: const BorderSide(color: AppColors.glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
          borderSide: const BorderSide(color: AppColors.goldHighlight, width: 1.2),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: const BorderSide(color: AppColors.glassBorder),
        ),
        titleTextStyle: s(size: 24, letterSpacing: 2.5),
        contentTextStyle:
            GoogleFonts.inter(color: AppColors.textPrimary, height: 1.5),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceElev,
        contentTextStyle: GoogleFonts.inter(color: AppColors.textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: pill(AppRadii.sm),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.goldHighlight
              : AppColors.textSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.goldPrimary.withValues(alpha: 0.35)
              : AppColors.surfaceElev,
        ),
        trackOutlineColor:
            const WidgetStatePropertyAll(AppColors.glassBorder),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.goldPrimary,
        inactiveTrackColor: AppColors.surfaceElev,
        thumbColor: AppColors.goldHighlight,
        overlayColor: AppColors.goldPrimary.withValues(alpha: 0.2),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.goldHighlight,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorSize: TabBarIndicatorSize.label,
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(color: AppColors.goldPrimary, width: 1.2),
          insets: EdgeInsets.symmetric(horizontal: 24),
        ),
        labelStyle: buttonLabel(color: AppColors.goldHighlight),
        unselectedLabelStyle: buttonLabel(color: AppColors.textSecondary),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.glassBorder,
        thickness: 0.6,
        space: 24,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.goldPrimary,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.goldPrimary,
        textColor: AppColors.textPrimary,
      ),
    );
  }
}
