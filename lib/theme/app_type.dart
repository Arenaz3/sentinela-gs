import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_theme.dart';

/// Estilos tipográficos da linguagem "Instrumento de Precisão".
///
/// Display = Bricolage Grotesque (títulos, números grandes).
/// Mono = JetBrains Mono (eyebrows, rótulos, telemetria, dados tabulares).
class AppType {
  AppType._();

  static const _tnum = [FontFeature.tabularFigures()];

  /// Rótulo "eyebrow": caixa-alta, mono, espaçado. (Use Text com .toUpperCase())
  static TextStyle eyebrow({Color color = AppColors.muted, double size = 10.5}) =>
      GoogleFonts.jetBrainsMono(
        color: color,
        fontSize: size,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.8,
      );

  /// Texto mono geral (telemetria, meta).
  static TextStyle mono({
    Color color = AppColors.muted,
    double size = 11,
    FontWeight weight = FontWeight.w400,
    double spacing = 0.2,
  }) =>
      GoogleFonts.jetBrainsMono(
        color: color,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: spacing,
      );

  /// Número grande de dado (tabular), em Bricolage para peso visual.
  static TextStyle figure({
    Color color = AppColors.text,
    double size = 30,
    FontWeight weight = FontWeight.w800,
  }) =>
      GoogleFonts.bricolageGrotesque(
        color: color,
        fontSize: size,
        fontWeight: weight,
        height: 1.0,
        fontFeatures: _tnum,
      );

  /// Número mono tabular (telemetria precisa).
  static TextStyle figureMono({
    Color color = AppColors.text,
    double size = 22,
    FontWeight weight = FontWeight.w700,
  }) =>
      GoogleFonts.jetBrainsMono(
        color: color,
        fontSize: size,
        fontWeight: weight,
        fontFeatures: _tnum,
        height: 1.0,
      );

  /// Título display (manchete/seção).
  static TextStyle display({
    Color color = AppColors.text,
    double size = 22,
    FontWeight weight = FontWeight.w700,
    double height = 1.05,
  }) =>
      GoogleFonts.bricolageGrotesque(
        color: color,
        fontSize: size,
        fontWeight: weight,
        height: height,
      );

  /// Corpo de texto.
  static TextStyle body({
    Color color = AppColors.muted,
    double size = 13,
    FontWeight weight = FontWeight.w400,
    double height = 1.4,
  }) =>
      GoogleFonts.bricolageGrotesque(
        color: color,
        fontSize: size,
        fontWeight: weight,
        height: height,
      );
}
