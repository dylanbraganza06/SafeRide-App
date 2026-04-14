import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  static const Color primaryColor = Color(0xFF3F51B5);
  static const Color primaryDark = Color(0xFF303F9F);
  static const Color primaryLight = Color(0xFF7986CB);
  static const Color accentColor = Color(0xFF536DFE);
  static const Color sosRed = Color(0xFFE53935);
  static const Color sosRedDark = Color(0xFFB71C1C);
  static const Color successGreen = Color(0xFF43A047);
  static const Color warningOrange = Color(0xFFFF8F00);
  static const Color riskYellow = Color(0xFFFDD835);
  static const Color surfaceColor = Color(0xFFF5F7FF);
  static const Color cardColor = Colors.white;

  static const Color excellentColor = Color(0xFF2E7D32);
  static const Color goodColor = Color(0xFF1565C0);
  static const Color moderateColor = Color(0xFFE65100);
  static const Color riskyColor = Color(0xFFC62828);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: accentColor,
        surface: surfaceColor,
        error: sosRed,
      ),
      textTheme: GoogleFonts.interTextTheme(),
      appBarTheme: AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          side: const BorderSide(color: primaryColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: sosRed),
        ),
      ),
      cardTheme: CardThemeData(
  elevation: 2,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
  color: cardColor,
),
      scaffoldBackgroundColor: surfaceColor,
    );
  }

  static Color getScoreColor(String classification) {
    switch (classification.toLowerCase()) {
      case 'excellent':
        return excellentColor;
      case 'good':
        return goodColor;
      case 'moderate':
        return moderateColor;
      case 'risky':
        return riskyColor;
      default:
        return moderateColor;
    }
  }

  static IconData getScoreIcon(String classification) {
    switch (classification.toLowerCase()) {
      case 'excellent':
        return Icons.verified;
      case 'good':
        return Icons.thumb_up;
      case 'moderate':
        return Icons.warning_amber;
      case 'risky':
        return Icons.dangerous;
      default:
        return Icons.help_outline;
    }
  }
}
