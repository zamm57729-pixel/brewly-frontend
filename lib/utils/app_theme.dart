import 'package:flutter/material.dart';

/// Palet warna Brewly: espresso pekat, kertas krem, dan terracotta.
class AppColors {
  static const coffee = Color(0xFF4A2A1C);
  static const darkCoffee = Color(0xFF20120C);
  static const lightCoffee = Color(0xFF946F5B);
  static const cream = Color(0xFFF3EADF);
  static const paper = Color(0xFFFFFBF4);
  static const latte = Color(0xFFE3D3C0);
  static const accent = Color(0xFFCB5B26);
  static const accentSoft = Color(0xFFF3CDAF);
  static const textGrey = Color(0xFF7D695B);
  static const hijau = Color(0xFF43684A);
  static const merah = Color(0xFFAE3B2C);
  static const kuning = Color(0xFFB9781F);
}

/// Gaya tipografi bersama.
class AppText {
  static const displayFont = 'DMSerifDisplay';

  /// Judul besar bergaya serif editorial.
  static TextStyle display(
    double size, {
    Color color = AppColors.darkCoffee,
    FontStyle style = FontStyle.normal,
    double height = 1.02,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: displayFont,
      fontSize: size,
      height: height,
      letterSpacing: letterSpacing,
      fontStyle: style,
      color: color,
      fontWeight: FontWeight.w400,
    );
  }

  /// Label kecil huruf kapital dengan jarak lebar.
  static const label = TextStyle(
    fontSize: 9.5,
    height: 1.2,
    letterSpacing: 1.8,
    fontWeight: FontWeight.w800,
    color: AppColors.textGrey,
  );
}

class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.coffee,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.darkCoffee,
      secondary: AppColors.accent,
      surface: AppColors.paper,
      error: AppColors.merah,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.cream,
      dividerColor: AppColors.latte,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.darkCoffee,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppText.display(24),
        iconTheme: const IconThemeData(color: AppColors.darkCoffee),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(fontSize: 14, height: 1.5, color: AppColors.darkCoffee),
        bodyMedium: TextStyle(fontSize: 13, height: 1.5, color: AppColors.darkCoffee),
        bodySmall: TextStyle(fontSize: 11.5, height: 1.4, color: AppColors.textGrey),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        hintStyle: const TextStyle(color: AppColors.lightCoffee, fontSize: 13.5),
        labelStyle: const TextStyle(color: AppColors.textGrey, fontSize: 13.5),
        floatingLabelStyle: const TextStyle(
          color: AppColors.coffee,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        prefixIconColor: AppColors.lightCoffee,
        suffixIconColor: AppColors.lightCoffee,
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.latte, width: 1.4),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.accent, width: 2),
        ),
        errorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.merah, width: 1.4),
        ),
        focusedErrorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.merah, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkCoffee,
          foregroundColor: AppColors.paper,
          disabledBackgroundColor: AppColors.lightCoffee.withValues(alpha: 0.35),
          disabledForegroundColor: AppColors.paper,
          elevation: 0,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.darkCoffee,
          side: const BorderSide(color: AppColors.darkCoffee, width: 1.2),
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accent,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.darkCoffee,
        foregroundColor: AppColors.paper,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.darkCoffee,
        contentTextStyle: const TextStyle(color: AppColors.paper, fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        titleTextStyle: AppText.display(22),
        contentTextStyle: const TextStyle(
          fontSize: 13,
          height: 1.55,
          color: AppColors.textGrey,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.accent,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.accent,
        selectionColor: AppColors.accentSoft,
        selectionHandleColor: AppColors.accent,
      ),
    );
  }
}
