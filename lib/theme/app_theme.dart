import 'package:flutter/material.dart';

class AppColors {
  // Paleta corporativa principal.
  static const Color brandYellow = Color(0xFFFEEF2F);
  static const Color primaryBlue = Color(0xFF2773BA);
  static const Color mediumBlue = Color(0xFF72A4D2);
  static const Color softBlue = Color(0xFF98BBDE);
  static const Color clearBlue = Color(0xFFCFE3F6);
  static const Color veryLightBlue = Color(0xFFE1EEF9);
  static const Color almostWhiteBlue = Color(0xFFEEF5FC);
  static const Color creamSoft = Color(0xFFFDFAD7);

  // Colores del logotipo de la abeja.
  static const Color beeYellow = Color(0xFFFCDA00);
  static const Color beeBlack = Color(0xFF231F20);
  static const Color wingBlue = Color(0xFFBAE4EF);
  static const Color wingDarkBlue = Color(0xFF6F9FAF);
  static const Color wingTransparentBlue = Color(0xFFEBF4F7);

  // Alias conservados para no duplicar valores en las pantallas existentes.
  static const Color honey = brandYellow;
  static const Color honeyDark = primaryBlue;
  static const Color cream = almostWhiteBlue;
  static const Color ink = beeBlack;
  static const Color softYellow = veryLightBlue;
  static const Color outline = clearBlue;
}

class AppFonts {
  static const String titles = 'LouisGeorgeCafe';
  static const String creative = 'Heatwood';
}

class AppTextStyles {
  static TextStyle title({double fontSize = 26, Color? color}) {
    return TextStyle(
      fontFamily: AppFonts.titles,
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      color: color ?? AppColors.primaryBlue,
    );
  }
}

class AppTheme {
  static ThemeData get light {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primaryBlue,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.primaryBlue,
          onPrimary: Colors.white,
          secondary: AppColors.brandYellow,
          onSecondary: AppColors.beeBlack,
          tertiary: AppColors.mediumBlue,
          surface: Colors.white,
          onSurface: AppColors.ink,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.cream,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.primaryBlue,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.title(fontSize: 18),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        labelStyle: const TextStyle(color: AppColors.primaryBlue),
        hintStyle: TextStyle(
          color: AppColors.mediumBlue.withValues(alpha: 0.65),
        ),
        prefixIconColor: AppColors.primaryBlue,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primaryBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.red.shade600, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.red.shade600, width: 2),
        ),
        errorStyle: TextStyle(
          color: Colors.red.shade700,
          fontWeight: FontWeight.w600,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryBlue,
          minimumSize: const Size.fromHeight(54),
          side: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaryBlue,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.brandYellow,
        foregroundColor: AppColors.beeBlack,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primaryBlue,
      ),
    );
  }
}
