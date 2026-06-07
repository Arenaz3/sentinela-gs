import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Paleta e tema do Sentinela — linguagem "Instrumento de Precisão".
///
/// Base carvão quase-preta, um único acento de brasa (âmbar) e azul-frio
/// reservado para "ao vivo"/dado. Tipografia: Bricolage Grotesque (display)
/// + JetBrains Mono (rótulos e dados, com numerais tabulares).
class AppColors {
  AppColors._();

  static const Color bg = Color(0xFF06080C); // base quase-preta
  static const Color surface = Color(0xFF0E1217);
  static const Color surfaceAlt = Color(0xFF141922);
  static const Color hairline = Color(0xFF222A33); // divisórias 1px
  static const Color hairlineSoft = Color(0xFF1A1F27);

  static const Color text = Color(0xFFECEFF3);
  static const Color muted = Color(0xFF7D8794);
  static const Color faint = Color(0xFF4C555F);

  static const Color ember = Color(0xFFF0883E); // acento / brasa
  static const Color blue = Color(0xFF58A6FF); // ao vivo / dado

  // Risco
  static const Color high = Color(0xFFF85149);
  static const Color medium = Color(0xFFF0883E);
  static const Color low = Color(0xFF3FB950);

  // Aliases de compatibilidade (telas legadas)
  static const Color orange = ember;
  static const Color red = high;
  static const Color green = low;
  static const Color border = hairline;
  static const Color textPrimary = text;
  static const Color textMuted = muted;
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final base = ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.ember,
        secondary: AppColors.blue,
        error: AppColors.high,
        surface: AppColors.surface,
        onPrimary: AppColors.bg,
        onSurface: AppColors.text,
      ),
      scaffoldBackgroundColor: AppColors.bg,
    );

    return base.copyWith(
      textTheme: GoogleFonts.bricolageGrotesqueTextTheme(base.textTheme)
          .apply(bodyColor: AppColors.text, displayColor: AppColors.text),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bg,
        foregroundColor: AppColors.text,
        elevation: 0,
        centerTitle: false,
      ),
      dividerColor: AppColors.hairline,
      dividerTheme: const DividerThemeData(
        color: AppColors.hairline,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(color: AppColors.text),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceAlt,
        labelStyle: GoogleFonts.jetBrainsMono(
          color: AppColors.muted,
          fontSize: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppColors.hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppColors.hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppColors.ember),
        ),
      ),
    );
  }
}
