import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/app_type.dart';

/// Componentes da linguagem "Instrumento de Precisão".

/// Rótulo eyebrow: caixa-alta, mono, espaçado, com ponto opcional.
class Eyebrow extends StatelessWidget {
  const Eyebrow(
    this.text, {
    super.key,
    this.color = AppColors.muted,
    this.dotColor,
    this.size = 10.5,
  });

  final String text;
  final Color color;
  final Color? dotColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (dotColor != null) ...[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
        ],
        Text(text.toUpperCase(), style: AppType.eyebrow(color: color, size: size)),
      ],
    );
  }
}

/// Divisória de 1px.
class Hairline extends StatelessWidget {
  const Hairline({super.key, this.color = AppColors.hairline, this.indent = 0});
  final Color color;
  final double indent;
  @override
  Widget build(BuildContext context) =>
      Container(height: 1, margin: EdgeInsets.only(left: indent), color: color);
}

/// Cabeçalho de seção numerado: "01 · TÍTULO" com hairline abaixo.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.index, this.title, {super.key, this.trailing});
  final String index;
  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(index, style: AppType.mono(color: AppColors.ember, size: 11, weight: FontWeight.w700)),
            const SizedBox(width: 10),
            Text(title.toUpperCase(), style: AppType.eyebrow(color: AppColors.text, size: 11)),
            const Spacer(),
            if (trailing != null)
              Text(trailing!, style: AppType.mono(color: AppColors.faint, size: 10)),
          ],
        ),
        const SizedBox(height: 8),
        const Hairline(),
      ],
    );
  }
}

/// Superfície com borda hairline, micro-marcas de canto e aresta de acento.
class PrecisionCard extends StatelessWidget {
  const PrecisionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.accent,
    this.ticks = false,
    this.borderColor = AppColors.hairline,
    this.background = AppColors.surface,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? accent;
  final bool ticks;
  final Color borderColor;
  final Color background;

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );

    if (accent != null) {
      content = Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          border: Border(left: BorderSide(color: accent!, width: 2.5)),
        ),
        child: content,
      );
    }

    if (ticks) {
      content = CustomPaint(foregroundPainter: _CornerTicksPainter(borderColor == AppColors.hairline ? AppColors.faint : borderColor), child: content);
    }
    return content;
  }
}

class _CornerTicksPainter extends CustomPainter {
  _CornerTicksPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    const m = 7.0; // comprimento da marca
    const i = 5.0; // inset
    final w = size.width, h = size.height;
    // 4 cantos em L
    canvas.drawPath(Path()..moveTo(i, i + m)..lineTo(i, i)..lineTo(i + m, i), p);
    canvas.drawPath(Path()..moveTo(w - i - m, i)..lineTo(w - i, i)..lineTo(w - i, i + m), p);
    canvas.drawPath(Path()..moveTo(i, h - i - m)..lineTo(i, h - i)..lineTo(i + m, h - i), p);
    canvas.drawPath(Path()..moveTo(w - i - m, h - i)..lineTo(w - i, h - i)..lineTo(w - i, h - i - m), p);
  }

  @override
  bool shouldRepaint(covariant _CornerTicksPainter old) => old.color != color;
}

/// Linha de ledger: rótulo + sublegenda + número tabular + unidade.
class LedgerRow extends StatelessWidget {
  const LedgerRow({
    super.key,
    required this.label,
    required this.value,
    this.sub,
    this.unit,
    this.icon,
    this.valueColor = AppColors.text,
  });

  final String label;
  final String value;
  final String? sub;
  final String? unit;
  final IconData? icon;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: AppColors.faint),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow(label, size: 10),
                if (sub != null) ...[
                  const SizedBox(height: 4),
                  Text(sub!, style: AppType.mono(color: AppColors.muted, size: 11)),
                ],
              ],
            ),
          ),
          Text(value, style: AppType.figure(color: valueColor, size: 26)),
          if (unit != null) ...[
            const SizedBox(width: 4),
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(unit!, style: AppType.mono(color: AppColors.faint, size: 10)),
            ),
          ],
        ],
      ),
    );
  }
}

/// Régua de assinatura (ticks + rótulos + marcador de brasa).
class TickRuler extends StatelessWidget {
  const TickRuler({
    super.key,
    required this.labels,
    this.markerFraction,
    this.markerLabel,
  });

  final List<String> labels;
  final double? markerFraction; // 0..1
  final String? markerLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: CustomPaint(
        painter: _RulerPainter(labels, markerFraction, markerLabel),
        size: Size.infinite,
      ),
    );
  }
}

class _RulerPainter extends CustomPainter {
  _RulerPainter(this.labels, this.markerFraction, this.markerLabel);
  final List<String> labels;
  final double? markerFraction;
  final String? markerLabel;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final line = Paint()
      ..color = AppColors.hairline
      ..strokeWidth = 1;
    final tick = Paint()
      ..color = AppColors.faint
      ..strokeWidth = 1;
    const baseY = 11.0;
    canvas.drawLine(const Offset(0, baseY), Offset(w, baseY), line);

    // ticks menores
    const minor = 40;
    for (double x = 0; x <= w; x += w / minor) {
      canvas.drawLine(Offset(x, baseY), Offset(x, baseY + 3), tick);
    }
    // ticks rotulados
    for (var i = 0; i < labels.length; i++) {
      final x = labels.length == 1 ? 0.0 : w * i / (labels.length - 1);
      canvas.drawLine(Offset(x.clamp(0.5, w - 0.5), baseY), Offset(x.clamp(0.5, w - 0.5), baseY + 6), line);
      final tp = TextPainter(
        text: TextSpan(text: labels[i], style: AppType.mono(color: AppColors.faint, size: 9)),
        textDirection: TextDirection.ltr,
      )..layout();
      var tx = x - tp.width / 2;
      tx = tx.clamp(0.0, w - tp.width);
      tp.paint(canvas, Offset(tx, baseY + 9));
    }
    // marcador
    if (markerFraction != null) {
      final mx = (w * markerFraction!).clamp(0.0, w);
      final mp = Paint()..color = AppColors.ember;
      canvas.drawLine(Offset(mx, baseY - 8), Offset(mx, baseY + 2), Paint()..color = AppColors.ember..strokeWidth = 1.5);
      final path = Path()
        ..moveTo(mx, baseY - 1)
        ..lineTo(mx - 4, baseY - 7)
        ..lineTo(mx + 4, baseY - 7)
        ..close();
      canvas.drawPath(path, mp);
      if (markerLabel != null) {
        final tp = TextPainter(
          text: TextSpan(text: markerLabel!, style: AppType.mono(color: AppColors.ember, size: 9, weight: FontWeight.w700)),
          textDirection: TextDirection.ltr,
        )..layout();
        var tx = mx - tp.width / 2;
        tx = tx.clamp(0.0, w - tp.width);
        tp.paint(canvas, Offset(tx, baseY + 9));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RulerPainter old) =>
      old.markerFraction != markerFraction || old.markerLabel != markerLabel;
}

/// Sparkline de área (atividade 24h).
class ActivitySparkline extends StatelessWidget {
  const ActivitySparkline({super.key, required this.values, this.height = 96});
  final List<double> values; // ex.: 24 buckets
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _SparkPainter(values)),
    );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.values);
  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final w = size.width, h = size.height;
    final maxV = values.reduce(math.max);
    final maxSafe = maxV <= 0 ? 1.0 : maxV;
    final n = values.length;
    double xAt(int i) => n == 1 ? 0 : w * i / (n - 1);
    double yAt(double v) => h - (v / maxSafe) * (h - 6) - 2;

    // baseline grid (3 linhas)
    final grid = Paint()
      ..color = AppColors.hairlineSoft
      ..strokeWidth = 1;
    for (var g = 1; g <= 3; g++) {
      final gy = h * g / 4;
      canvas.drawLine(Offset(0, gy), Offset(w, gy), grid);
    }

    final line = Path();
    for (var i = 0; i < n; i++) {
      final x = xAt(i), y = yAt(values[i]);
      if (i == 0) {
        line.moveTo(x, y);
      } else {
        line.lineTo(x, y);
      }
    }
    // área
    final area = Path.from(line)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x55F0883E), Color(0x00F0883E)],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = AppColors.ember
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round,
    );

    // pico
    var peakI = 0;
    for (var i = 1; i < n; i++) {
      if (values[i] > values[peakI]) peakI = i;
    }
    final px = xAt(peakI), py = yAt(values[peakI]);
    canvas.drawLine(Offset(px, py), Offset(px, h), Paint()..color = const Color(0x55F0883E)..strokeWidth = 1);
    canvas.drawCircle(Offset(px, py), 3.2, Paint()..color = AppColors.ember);
    canvas.drawCircle(Offset(px, py), 3.2, Paint()..color = AppColors.bg..style = PaintingStyle.stroke..strokeWidth = 1.4);
  }

  @override
  bool shouldRepaint(covariant _SparkPainter old) => old.values != values;
}

/// Glow quente de horizonte (limbo da Terra) — usado no fundo.
class HorizonGlow extends StatelessWidget {
  const HorizonGlow({super.key});
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: 320,
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, 1.4),
              radius: 1.1,
              colors: [Color(0x33F0883E), Color(0x110E1217), Color(0x0006080C)],
              stops: [0.0, 0.45, 1.0],
            ),
          ),
        ),
      ),
    );
  }
}
