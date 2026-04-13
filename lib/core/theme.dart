import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Primary Palette - Professional Slate & Cyber Neon
  static const Color slateBlack = Color(0xFF050709); // Deeper, more professional black
  static const Color slateCard = Color(0xFF0D1117);  // Card background
  static const Color cyberCyan = Color(0xFF00F5FF);
  static const Color royalPurple = Color(0xFF9D50BB);
  static const Color neonPink = Color(0xFFFF2D55);
  
  static const Color glassBorder = Color(0x33FFFFFF);
  static const Color insightGray = Color(0xFF8B949E);

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: slateBlack,
    primaryColor: cyberCyan,
    colorScheme: const ColorScheme.dark(
      primary: cyberCyan,
      secondary: royalPurple,
      surface: slateCard,
      error: neonPink,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    textTheme: GoogleFonts.outfitTextTheme(
      ThemeData.dark().textTheme.apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
    ).copyWith(
      displayLarge: GoogleFonts.outfit(
        color: Colors.white,
        fontSize: 32,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      titleLarge: GoogleFonts.outfit(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: GoogleFonts.outfit(
        color: insightGray,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
    ),
    useMaterial3: true,
  );

  // Gradient Tokens
  static const LinearGradient cyberGradient = LinearGradient(
    colors: [cyberCyan, royalPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static BoxDecoration cyberContainer = BoxDecoration(
    color: slateCard,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: glassBorder),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.5),
        blurRadius: 20,
        offset: const Offset(0, 10),
      ),
    ],
  );
}
