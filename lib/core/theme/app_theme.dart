import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Palette violette distinctive
  static const Color primary = Color(0xFF8B5CF6);       // violet vif
  static const Color primaryDark = Color(0xFF6D28D9);   // violet foncé
  static const Color primaryLight = Color(0xFFA78BFA);  // violet clair
  static const Color background = Color(0xFF0D0517);    // noir violacé
  static const Color surface = Color(0xFF1A0E2E);       // violet très sombre
  static const Color card = Color(0xFF2E1760);           // violet moyen
  static const Color accent = Color(0xFFFFB703);         // or/ambre pour contraste
  static const Color accentPink = Color(0xFFEC4899);    // rose pour variety
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF10B981);
  static const Color textPrimary = Color(0xFFF5F3FF);
  static const Color textSecondary = Color(0xFF9CA3AF);

  static ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        primaryColor: primary,
        colorScheme: const ColorScheme.dark(
          primary: primary,
          secondary: accent,
          surface: surface,
          error: error,
        ),
        textTheme: GoogleFonts.spaceGroteskTextTheme(
          const TextTheme(
            headlineLarge: TextStyle(
                color: textPrimary, fontSize: 32, fontWeight: FontWeight.bold),
            headlineMedium: TextStyle(
                color: textPrimary, fontSize: 24, fontWeight: FontWeight.bold),
            titleLarge: TextStyle(
                color: textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
            titleMedium: TextStyle(color: textPrimary, fontSize: 16),
            bodyLarge: TextStyle(color: textPrimary, fontSize: 15),
            bodyMedium: TextStyle(color: textSecondary, fontSize: 14),
            labelLarge: TextStyle(
                color: textPrimary, fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.spaceGrotesk(
            color: textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
          iconTheme: const IconThemeData(color: textPrimary),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 54),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            elevation: 8,
            shadowColor: primary.withValues(alpha: 0.5),
            textStyle: GoogleFonts.spaceGrotesk(
                fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: primaryLight.withValues(alpha: 0.3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: primaryLight.withValues(alpha: 0.2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: primary, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: error),
          ),
          labelStyle: const TextStyle(color: textSecondary),
          hintStyle: const TextStyle(color: textSecondary),
          prefixIconColor: primary,
        ),
        cardTheme: CardThemeData(
          color: surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: surface,
          contentTextStyle: TextStyle(color: textPrimary),
        ),
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected) ? primary : Colors.transparent),
          side: const BorderSide(color: primary, width: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      );
}
