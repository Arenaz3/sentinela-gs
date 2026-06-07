import 'package:flutter/material.dart';
import '../models/risk_level.dart';

/// Pílula compacta indicando o nível de risco com cor + ícone + rótulo.
class RiskBadge extends StatelessWidget {
  const RiskBadge(this.risk, {super.key, this.compact = false});

  final RiskLevel risk;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: risk.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: risk.color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(risk.icon, size: compact ? 13 : 15, color: risk.color),
          const SizedBox(width: 5),
          Text(
            risk.label,
            style: TextStyle(
              color: risk.color,
              fontSize: compact ? 11 : 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
