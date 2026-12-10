import 'package:flutter/material.dart';

class C {
  static const green = Color(0xFF173F35);
  static const sage = Color(0xFF285C4D);
  static const sand = Color(0xFFD8C7A3);
  static const ivory = Color(0xFFF7F6F0);
  static const soft = Color(0xFFE8EDE6);
  static const muted = Color(0xFF737C75);
  static const line = Color(0xFFE6E8E2);
  static const success = Color(0xFF287A52);
  static const warning = Color(0xFFB7791F);
  static const coral = Color(0xFFC87961);
  static const blue = Color(0xFF527C91);
}

class AppTheme {
  static ThemeData get light => _make(Brightness.light);
  static ThemeData get dark => _make(Brightness.dark);

  static ThemeData _make(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: C.green,
      brightness: brightness,
      primary: isDark ? const Color(0xFF9BC6B2) : C.green,
      secondary: C.sage,
      surface: isDark ? const Color(0xFF1B2822) : Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? const Color(0xFF101814) : C.ivory,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? const Color(0xFF101814) : C.ivory,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: isDark ? const Color(0xFF1B2822) : Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: isDark ? const Color(0xFF2A3931) : C.line),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF1B2822) : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? const Color(0xFF9BC6B2) : C.green,
          foregroundColor: isDark ? C.green : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          minimumSize: const Size(0, 48),
        ),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, letterSpacing: -.5),
        titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        bodyMedium: TextStyle(fontSize: 13, height: 1.45),
        bodySmall: TextStyle(fontSize: 11, color: C.muted),
      ),
    );
  }
}
