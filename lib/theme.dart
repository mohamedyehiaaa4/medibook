import 'package:flutter/material.dart';

const teal = Color(0xFF00897B);
const background = Color(0xFFF5F5F5);
const secondaryGrey = Color(0xFF757575);

// Name text: 16sp bold. Secondary text: 14sp grey.
const nameStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.bold);
const secondaryStyle = TextStyle(fontSize: 14, color: secondaryGrey);
const errorStyle = TextStyle(color: Colors.red);

// 16dp page padding; cards get 4dp vertical margin -> 8dp between cards.
const pagePadding = EdgeInsets.all(16);

ThemeData buildTheme() {
  final rounded8 = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8),
  );
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: teal,
      primary: teal,
      onPrimary: Colors.white,
      error: Colors.red,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: background,
    appBarTheme: const AppBarTheme(
      backgroundColor: teal,
      foregroundColor: Colors.white,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.white,
      shape: rounded8,
      margin: const EdgeInsets.symmetric(vertical: 4),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: teal,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48), // full width, 48dp high
        shape: rounded8,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: teal,
        side: const BorderSide(color: teal),
        minimumSize: const Size.fromHeight(48),
        shape: rounded8,
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(errorStyle: errorStyle),
  );
}
