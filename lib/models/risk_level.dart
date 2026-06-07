import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Nível de risco de um foco de calor (ou de uma região agregada).
enum RiskLevel {
  baixo,
  medio,
  alto;

  String get label => switch (this) {
        RiskLevel.baixo => 'Baixo',
        RiskLevel.medio => 'Médio',
        RiskLevel.alto => 'Alto',
      };

  Color get color => switch (this) {
        RiskLevel.baixo => AppColors.green,
        RiskLevel.medio => AppColors.orange,
        RiskLevel.alto => AppColors.red,
      };

  IconData get icon => switch (this) {
        RiskLevel.baixo => Icons.check_circle_outline,
        RiskLevel.medio => Icons.warning_amber_rounded,
        RiskLevel.alto => Icons.local_fire_department,
      };

  /// Peso numérico para ordenação por severidade.
  int get weight => switch (this) {
        RiskLevel.baixo => 0,
        RiskLevel.medio => 1,
        RiskLevel.alto => 2,
      };
}
