import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Brand
  static const Color accent = Color(0xFFFF8C00);
  static const Color accentDark = Color(0xFFFF5500);
  static const Color accentLight = Color(0x1AFF8C00);
  static const Color accentMid = Color(0x33FF8C00);

  // Semantic
  static const Color green = Color(0xFF30D158);
  static const Color greenLight = Color(0x1F30D158);
  static const Color red = Color(0xFFFF453A);
  static const Color redLight = Color(0x1AFF453A);
  static const Color blue = Color(0xFF0A84FF);
  static const Color blueLight = Color(0x1A0A84FF);
  static const Color purple = Color(0xFFBF5AF2);
  static const Color purpleLight = Color(0x1ABF5AF2);

  // Light theme
  static const Color bgLight = Color(0xFFF5F5F7);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color textLight = Color(0xFF1C1C1E);
  static const Color text2Light = Color(0xFF6B6B70);
  static const Color text3Light = Color(0xFFC7C7CC);
  static const Color borderLight = Color(0x12000000);

  // Dark theme
  static const Color bgDark = Color(0xFF111113);
  static const Color cardDark = Color(0xFF1C1C1E);
  static const Color textDark = Color(0xFFFFFFFF);
  static const Color text2Dark = Color(0xFFAEAEB2);
  static const Color text3Dark = Color(0xFF48484A);
  static const Color borderDark = Color(0x17FFFFFF);

  static LinearGradient get accentGradient => const LinearGradient(
        colors: [Color(0xFFFF9500), Color(0xFFFF5500)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static BoxShadow get cardShadow => BoxShadow(
        color: Colors.black.withOpacity(0.07),
        blurRadius: 12,
        offset: const Offset(0, 1),
      );

  static BoxShadow get cardShadowDark => BoxShadow(
        color: Colors.black.withOpacity(0.35),
        blurRadius: 12,
        offset: const Offset(0, 1),
      );

  static BoxShadow get fabShadow => BoxShadow(
        color: const Color(0xFFFF8C00).withOpacity(0.5),
        blurRadius: 20,
        offset: const Offset(0, 4),
      );
}

class AppTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.bgLight,
      colorScheme: ColorScheme.light(
        primary: AppColors.accent,
        secondary: AppColors.accent,
        surface: AppColors.cardLight,
        error: AppColors.red,
        onPrimary: Colors.white,
        onSurface: AppColors.textLight,
      ),
      textTheme: _buildTextTheme(AppColors.textLight),
      cardTheme: CardThemeData(
        color: AppColors.cardLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        shadowColor: Colors.transparent,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bgLight,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.nunito(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: AppColors.textLight,
          letterSpacing: -0.3,
        ),
        iconTheme: const IconThemeData(color: AppColors.accent),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.text2Light,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        shape: CircleBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bgLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        hintStyle: TextStyle(color: AppColors.text3Light),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.bgLight,
        selectedColor: AppColors.accent,
        side: BorderSide(color: AppColors.borderLight),
        labelStyle:
            GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        shape: const StadiumBorder(),
      ),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgDark,
      colorScheme: ColorScheme.dark(
        primary: AppColors.accent,
        secondary: AppColors.accent,
        surface: AppColors.cardDark,
        error: AppColors.red,
        onPrimary: Colors.white,
        onSurface: AppColors.textDark,
      ),
      textTheme: _buildTextTheme(AppColors.textDark),
      cardTheme: CardThemeData(
        color: AppColors.cardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bgDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.nunito(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: AppColors.textDark,
          letterSpacing: -0.3,
        ),
        iconTheme: const IconThemeData(color: AppColors.accent),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF2C2C2E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        hintStyle: const TextStyle(color: AppColors.text3Dark),
      ),
    );
  }

  static TextTheme _buildTextTheme(Color baseColor) {
    return TextTheme(
      displayLarge: GoogleFonts.nunito(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          color: baseColor,
          letterSpacing: -1),
      displayMedium: GoogleFonts.nunito(
          fontSize: 28, fontWeight: FontWeight.w800, color: baseColor),
      displaySmall: GoogleFonts.nunito(
          fontSize: 24, fontWeight: FontWeight.w800, color: baseColor),
      headlineLarge: GoogleFonts.nunito(
          fontSize: 22, fontWeight: FontWeight.w800, color: baseColor),
      headlineMedium: GoogleFonts.nunito(
          fontSize: 19, fontWeight: FontWeight.w800, color: baseColor),
      headlineSmall: GoogleFonts.nunito(
          fontSize: 17, fontWeight: FontWeight.w700, color: baseColor),
      titleLarge: GoogleFonts.nunito(
          fontSize: 15, fontWeight: FontWeight.w700, color: baseColor),
      titleMedium: GoogleFonts.nunito(
          fontSize: 14, fontWeight: FontWeight.w700, color: baseColor),
      titleSmall: GoogleFonts.nunito(
          fontSize: 13, fontWeight: FontWeight.w600, color: baseColor),
      bodyLarge: GoogleFonts.nunito(
          fontSize: 15, fontWeight: FontWeight.w400, color: baseColor),
      bodyMedium: GoogleFonts.nunito(
          fontSize: 14, fontWeight: FontWeight.w400, color: baseColor),
      bodySmall: GoogleFonts.nunito(
          fontSize: 12, fontWeight: FontWeight.w400, color: baseColor),
      labelLarge: GoogleFonts.nunito(
          fontSize: 13, fontWeight: FontWeight.w700, color: baseColor),
      labelMedium: GoogleFonts.nunito(
          fontSize: 12, fontWeight: FontWeight.w700, color: baseColor),
      labelSmall: GoogleFonts.nunito(
          fontSize: 11, fontWeight: FontWeight.w700, color: baseColor),
    );
  }
}
