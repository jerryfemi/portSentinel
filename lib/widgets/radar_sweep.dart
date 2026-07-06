import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class RadarSweep extends StatefulWidget {
  final double size;

  const RadarSweep({super.key, this.size = 200});

  @override
  State<RadarSweep> createState() => _RadarSweepState();
}

class _RadarSweepState extends State<RadarSweep>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _RadarPainter(_controller.value),
        );
      },
    );
  }
}

class _RadarPainter extends CustomPainter {
  final double sweepProgress;

  _RadarPainter(this.sweepProgress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Draw grid circles
    final gridPaint = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int i = 1; i <= 3; i++) {
      canvas.drawCircle(center, radius * (i / 3), gridPaint);
    }

    // Draw crosshairs
    canvas.drawLine(
      Offset(0, center.dy),
      Offset(size.width, center.dy),
      gridPaint,
    );
    canvas.drawLine(
      Offset(center.dx, 0),
      Offset(center.dx, size.height),
      gridPaint,
    );

    // Draw sweep
    final sweepPaint = Paint()
      ..shader = SweepGradient(
        center: Alignment.center,
        colors: [
          Colors.transparent,
          AppColors.accent.withValues(alpha: 0.2),
          AppColors.accent.withValues(alpha: 0.95),
        ],
        stops: const [0.0, 0.8, 1.0],
        transform: GradientRotation(sweepProgress * 2 * pi),
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.fill;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      sweepProgress * 2 * pi,
      pi / 2, // 90-degree sweep angle
      true,
      sweepPaint,
    );

    // Draw the bright leading edge beam of the sweep
    final beamAngle = sweepProgress * 2 * pi + pi / 2;
    
    // Draw the glow first
    final glowPaint = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.5)
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke
      ..imageFilter = ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0);

    canvas.drawLine(
      center,
      Offset(center.dx + cos(beamAngle) * radius, center.dy + sin(beamAngle) * radius),
      glowPaint,
    );

    // Draw the sharp core of the beam
    final corePaint = Paint()
      ..color = AppColors.accent
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      center,
      Offset(center.dx + cos(beamAngle) * radius, center.dy + sin(beamAngle) * radius),
      corePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) {
    return oldDelegate.sweepProgress != sweepProgress;
  }
}
