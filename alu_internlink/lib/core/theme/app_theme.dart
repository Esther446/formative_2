import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── ALU InternLink Color System — ALU Brand Palette ──────────────────────────
class AppColors {
  // ── ALU Brand Core ──────────────────────────────────────────────────────────
  static const Color aluNavy       = Color(0xFF0D2B6B); // deep navy (logo bg)
  static const Color aluNavyLight  = Color(0xFF1A3D82); // lighter navy for cards
  static const Color aluNavyDark   = Color(0xFF071A46); // darkest navy for depth
  static const Color aluRed        = Color(0xFFCC1526); // ALU crimson red
  static const Color aluRedLight   = Color(0xFFE8293C); // lighter red for hover
  static const Color aluRedDark    = Color(0xFF9E0F1C); // darker red for pressed

  // ── Primary brand aliases ───────────────────────────────────────────────────
  static const Color primary       = aluNavy;
  static const Color primaryLight  = aluNavyLight;
  static const Color primaryDark   = aluNavyDark;
  static const Color accent        = aluRed;
  static const Color accentLight   = aluRedLight;

  // ── Gradient stops ──────────────────────────────────────────────────────────
  static const Color gradientStart = aluNavyDark;
  static const Color gradientEnd   = aluNavyLight;

  // ── Background layers ───────────────────────────────────────────────────────
  static const Color background     = Color(0xFFF4F6FB); // very light blue-white
  static const Color surface        = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFEEF1F8); // subtle navy tint

  // ── Text ────────────────────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFF071A46); // darkest navy for text
  static const Color textSecondary = Color(0xFF4A5A7A); // muted navy
  static const Color textMuted     = Color(0xFF8A97B5); // light navy-grey

  // ── Status colors ───────────────────────────────────────────────────────────
  static const Color success    = Color(0xFF1A8C5B);
  static const Color warning    = Color(0xFFD97706);
  static const Color error      = Color(0xFFCC1526); // match ALU red
  static const Color info       = Color(0xFF1A3D82);

  // ── Application status ──────────────────────────────────────────────────────
  static const Color statusApplied     = aluNavy;
  static const Color statusReview      = Color(0xFFD97706);
  static const Color statusShortlisted = Color(0xFF1A3D82);
  static const Color statusAccepted    = Color(0xFF1A8C5B);
  static const Color statusClosed      = Color(0xFF8A97B5);

  // ── Category colors ─────────────────────────────────────────────────────────
  static const Color catDesign      = Color(0xFFCC1526); // ALU red
  static const Color catEngineering = aluNavy;
  static const Color catMarketing   = Color(0xFFD97706);
  static const Color catData        = Color(0xFF1A8C5B);
  static const Color catOther       = Color(0xFF6B4FA8);

  // ── Card / border ───────────────────────────────────────────────────────────
  static const Color cardBorder = Color(0xFFD8DFF0);
  static const Color divider    = Color(0xFFEEF1F8);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.aluNavy,
        secondary: AppColors.aluRed,
        surface: AppColors.surface,
        error: AppColors.error,
      ),
      textTheme: GoogleFonts.outfitTextTheme().apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.aluNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: GoogleFonts.outfit(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.aluRed,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.outfit(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            letterSpacing: 0.3,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.aluNavy, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.aluRed),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        prefixIconColor: AppColors.aluNavy,
        hintStyle: GoogleFonts.outfit(
          color: AppColors.textMuted,
          fontSize: 14,
        ),
        labelStyle: GoogleFonts.outfit(
          color: AppColors.textSecondary,
          fontSize: 14,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.aluRed,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceVariant,
        selectedColor: AppColors.aluNavy,
        labelStyle: GoogleFonts.outfit(fontSize: 12),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  // ── Gradient helpers ─────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [AppColors.aluNavyDark, AppColors.aluNavy],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient splashGradient = LinearGradient(
    colors: [AppColors.aluNavyDark, AppColors.aluNavy, AppColors.aluNavyLight],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [AppColors.aluNavy, AppColors.aluNavyLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient redGradient = LinearGradient(
    colors: [AppColors.aluRedDark, AppColors.aluRed],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static BoxDecoration gradientCard({double radius = 20}) => BoxDecoration(
        gradient: cardGradient,
        borderRadius: BorderRadius.circular(radius),
      );
}
