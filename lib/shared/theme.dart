import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // --- PALETTE "SOFT BERRY" ---
  static const Color primaryColor = Color(
    0xFFB3566D,
  ); // Un rosa antico più profondo
  static const Color primaryContainer = Color(
    0xFFFCEAEF,
  ); // Un rosa molto chiaro per gli indicatori
  static const Color backgroundColor = Color(
    0xFFFDF7F8,
  ); // Sfondo quasi bianco con una punta di rosa
  static const Color surfaceColor =
      Colors.white; // Le card rimangono bianche per contrasto
  static const Color textColor = Color(
    0xFF2E2527,
  ); // Un marrone scuro quasi nero
  static const Color subtleTextColor = Color(
    0xFF7A6A6D,
  ); // Grigio-rosa per i sottotitoli

  // --- TEMA "SOFT UI" ---
  static final ThemeData lightTheme = ThemeData(
    useMaterial3:
        true, // Usiamo M3 come base, ma lo personalizziamo pesantemente
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: Brightness.light,
      primary: primaryColor,
      background: backgroundColor,
      surface: surfaceColor,
      onPrimary: Colors.white,
      onBackground: textColor,
      onSurface: textColor,
    ),

    scaffoldBackgroundColor: backgroundColor,

    // Nuova tipografia: Inter
    textTheme: GoogleFonts.interTextTheme(
      ThemeData.light().textTheme,
    ).apply(bodyColor: textColor, displayColor: textColor),

    // Stile AppBar
    appBarTheme: AppBarTheme(
      backgroundColor: backgroundColor,
      foregroundColor: textColor,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w600, // Semibold
        color: textColor,
      ),
    ),

    // Stile Pulsanti a "pillola"
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: primaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        elevation: 1, // Ombra molto sottile
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.bold),
      ),
    ),

    // Stile Card con bordi
    cardTheme: CardThemeData(
      elevation: 0,
      color: surfaceColor,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.grey.shade200, width: 1.5),
      ),
    ),

    // Stile Campi di Testo
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
      labelStyle: TextStyle(color: subtleTextColor),
    ),

    // Stile Dialoghi
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: surfaceColor,
      elevation: 2,
    ),

    // Stile NavigationRail
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: surfaceColor,
      indicatorColor: primaryContainer,
      selectedIconTheme: const IconThemeData(color: primaryColor),
      selectedLabelTextStyle: TextStyle(
        color: primaryColor,
        fontWeight: FontWeight.bold,
        fontFamily: GoogleFonts.inter().fontFamily,
      ),
      unselectedLabelTextStyle: TextStyle(
        fontFamily: GoogleFonts.inter().fontFamily,
      ),
    ),
  );
}
