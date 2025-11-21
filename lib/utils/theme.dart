import 'package:flutter/material.dart';

final appTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF007aff),
    brightness: Brightness.light,
  ),
  scaffoldBackgroundColor: const Color(0xFFF5F7FA),
  cardTheme: CardThemeData(
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
    ),
    color: Colors.white.withValues(alpha: 0.9),
  ),
  textTheme: const TextTheme(
    headlineLarge: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: Color(0xFF1A1D1F),
      letterSpacing: -0.5,
    ),
    headlineMedium: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w600,
      color: Color(0xFF1A1D1F),
      letterSpacing: -0.3,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: Color(0xFF6F767E),
      height: 1.5,
    ),
  ),
);

// Colores principales estilo Apple
const Color appleBlue = Color(0xFF007AFF);
const Color appleRed = Color(0xFFFF3B30);
const Color appleGreen = Color(0xFF34C759);
const Color appleOrange = Color(0xFFFF9500);
const Color applePurple = Color(0xFF5856D6);

const Color bgLight = Color(0xFFF5F7FA);
const Color textDark = Color(0xFF1A1D1F);
const Color textGray = Color(0xFF6F767E);
const Color borderLight = Color(0xFFE4E7EB);

// Gradientes Apple
const LinearGradient appleBlueGradient = LinearGradient(
  colors: [Color(0xFF007AFF), Color(0xFF0051D5)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const LinearGradient appleRedGradient = LinearGradient(
  colors: [Color(0xFFFF3B30), Color(0xFFD01F1F)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
