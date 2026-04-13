import 'dart:math';
import 'package:flutter/material.dart';
import '../core/theme.dart';

class SpeedometerGauge extends StatefulWidget {
  final double value;
  final double max;
  final String unit;

  const SpeedometerGauge({
    super.key,
    required this.value,
    this.max = 500.0,
    this.unit = "WATTS",
  });

  @override
  State<SpeedometerGauge> createState() => _SpeedometerGaugeState();
}

class _SpeedometerGaugeState extends State<SpeedometerGauge> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );
    _controller.forward(from: 0.0);
  }

  @override
  void didUpdateWidget(SpeedometerGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final animatedValue = widget.value * _animation.value;
        return CustomPaint(
          size: const Size(300, 300),
          painter: SpeedometerPainter(
            value: animatedValue,
            max: widget.max,
            unit: widget.unit,
          ),
        );
      },
    );
  }
}

class SpeedometerPainter extends CustomPainter {
  final double value;
  final double max;
  final String unit;

  SpeedometerPainter({
    required this.value,
    required this.max,
    required this.unit,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2) * 0.9;
    
    // 1. Draw Background Track
    final trackPaint = Paint()
      ..color = AppTheme.slateCard.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 15
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi * 0.75,
      pi * 1.5,
      false,
      trackPaint,
    );

    // 2. Draw Progress Glow
    final progressPaint = Paint()
      ..shader = const SweepGradient(
        colors: [AppTheme.royalPurple, AppTheme.cyberCyan],
        stops: [0.0, 1.0],
        startAngle: pi * 0.75,
        endAngle: pi * 2.25,
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 15
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

    // Scaling: We use a Log-ish scaling or just a lower max for better visibility
    // If the user says 19w looks like 1.9, it's because the sweep calculation is:
    // (value / max) * pi * 1.5. If max is 1000, 19/1000 is 0.019 (very small).
    // Let's set a lower dynamic max or fix the sensitivity.
    double sweepAngle = (value / max) * pi * 1.5;
    if (sweepAngle > pi * 1.5) sweepAngle = pi * 1.5;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi * 0.75,
      sweepAngle,
      false,
      progressPaint,
    );

    // 3. Draw Ticks
    final tickPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 2;

    for (int i = 0; i <= 10; i++) {
      double angle = pi * 0.75 + (i / 10) * pi * 1.5;
      Offset p1 = center + Offset(cos(angle) * (radius - 12), sin(angle) * (radius - 12));
      Offset p2 = center + Offset(cos(angle) * (radius + 5), sin(angle) * (radius + 5));
      canvas.drawLine(p1, p2, tickPaint);
      
      // Add numeric labels sparingly
      if (i % 2 == 0) {
        final val = (i / 10 * max).toInt();
        final tp = TextPainter(
          text: TextSpan(text: "$val", style: const TextStyle(fontSize: 10, color: Colors.white38)),
          textDirection: TextDirection.ltr,
        )..layout();
        final labelOffset = center + Offset(cos(angle) * (radius - 30), sin(angle) * (radius - 30)) - Offset(tp.width/2, tp.height/2);
        tp.paint(canvas, labelOffset);
      }
    }

    // 4. Draw Needle (More aggressive glow)
    final needlePaint = Paint()
      ..color = AppTheme.cyberCyan
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
      
    final needleGlowPaint = Paint()
      ..color = AppTheme.cyberCyan.withOpacity(0.5)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    double needleAngle = pi * 0.75 + sweepAngle;
    Offset needleTip = center + Offset(cos(needleAngle) * (radius - 15), sin(needleAngle) * (radius - 15));
    canvas.drawLine(center, needleTip, needleGlowPaint);
    canvas.drawLine(center, needleTip, needlePaint);

    // 5. Center Hub
    canvas.drawCircle(center, 12, Paint()..color = AppTheme.slateBlack);
    canvas.drawCircle(center, 8, Paint()..color = AppTheme.cyberCyan);

    // 6. Text Labels (Digital Font)
    final textPainter = TextPainter(
      text: TextSpan(
        text: value.toStringAsFixed(0),
        style: const TextStyle(
          fontSize: 60,
          fontWeight: FontWeight.bold,
          color: AppTheme.cyberCyan,
          shadows: [
            Shadow(color: AppTheme.cyberCyan, blurRadius: 20),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, center - Offset(textPainter.width / 2, textPainter.height / 2 + 10));

    final unitPainter = TextPainter(
      text: TextSpan(
        text: unit,
        style: TextStyle(
          fontSize: 14,
          letterSpacing: 4,
          color: Colors.white.withOpacity(0.6),
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    unitPainter.layout();
    unitPainter.paint(canvas, center - Offset(unitPainter.width / 2, -35));
  }

  @override
  bool shouldRepaint(covariant SpeedometerPainter oldDelegate) {
    return oldDelegate.value != value;
  }
}
