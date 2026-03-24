import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData lightTheme(bool isArabic) {
    var theme = ThemeData(
      brightness: Brightness.light,
      primaryColor: const Color(0xFF0052CC), // Example SaaS premium blue
      scaffoldBackgroundColor: const Color(0xFFF4F5F7),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
    );
    
    return theme.copyWith(
      textTheme: isArabic 
          ? GoogleFonts.cairoTextTheme(theme.textTheme) 
          : GoogleFonts.interTextTheme(theme.textTheme),
    );
  }

  static ThemeData darkTheme(bool isArabic) {
    var theme = ThemeData(
      brightness: Brightness.dark,
      primaryColor: const Color(0xFF4C9AFF),
      scaffoldBackgroundColor: const Color(0xFF1E1E1E),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF2A2A2A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    );

    return theme.copyWith(
      textTheme: isArabic 
          ? GoogleFonts.cairoTextTheme(theme.textTheme) 
          : GoogleFonts.interTextTheme(theme.textTheme),
    );
  }
}
