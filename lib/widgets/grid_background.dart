import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../theme/app_colors.dart';

class GridBackground extends StatefulWidget {
  final Widget child;

  const GridBackground({super.key, required this.child});

  @override
  State<GridBackground> createState() => _GridBackgroundState();
}

class _GridBackgroundState extends State<GridBackground>
    with SingleTickerProviderStateMixin {
  Offset? _targetMousePos;
  Offset? _currentMousePos;
  late Ticker _ticker;
  double _time = 0.0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      setState(() {
        _time = elapsed.inMilliseconds / 1000.0;
        // Smoothly interpolate current mouse position towards target
        if (_targetMousePos != null) {
          if (_currentMousePos == null) {
            _currentMousePos = _targetMousePos;
          } else {
            _currentMousePos = Offset.lerp(
              _currentMousePos,
              _targetMousePos,
              0.1,
            );
          }
        } else if (_currentMousePos != null) {
          // If mouse left, slowly fade the effect out by moving it off-screen or nullifying
          _currentMousePos = null;
        }
      });
    });
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: (event) {
        _targetMousePos = event.localPosition;
      },
      onExit: (event) {
        _targetMousePos = null;
      },
      child: Container(
        color: AppColors.background,
        child: CustomPaint(
          painter: _ParticlePainter(_currentMousePos, _time),
          child: widget.child,
        ),
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final Offset? mousePos;
  final double time;

  _ParticlePainter(this.mousePos, this.time);

  @override
  void paint(Canvas canvas, Size size) {
    const double spacing = 28.0;
    const double interactionRadius = 200.0;

    final dotPaint = Paint()..style = PaintingStyle.fill;

    for (double y = 0; y < size.height; y += spacing) {
      for (double x = 0; x < size.width; x += spacing) {
        // Base idle sway using sine waves
        final double swayX = sin(time * 0.5 + y * 0.05) * 2.0;
        final double swayY = cos(time * 0.5 + x * 0.05) * 2.0;

        double px = x + swayX;
        double py = y + swayY;

        double alpha = 0.05;
        double dotSize = 1.0;
        Color dotColor = AppColors.surfaceHighlight;

        // Mouse interaction
        if (mousePos != null) {
          final double dx = mousePos!.dx - px;
          final double dy = mousePos!.dy - py;
          final double distance = sqrt(dx * dx + dy * dy);

          if (distance < interactionRadius) {
            // How close it is (0.0 to 1.0)
            final double intensity = 1.0 - (distance / interactionRadius);

            // Lighten up
            alpha = 0.05 + (intensity * 0.75); // Up to 0.8 opacity
            dotColor = Color.lerp(
              AppColors.surfaceHighlight,
              AppColors.accent,
              intensity,
            )!;
            dotSize = 1.5 + (intensity * 2.0); // Slightly larger when close

            // Sway tracking (repel slightly or pull slightly - let's do a gentle repel)
            final double repelFactor = intensity * 8.0;
            if (distance > 0) {
              px -= (dx / distance) * repelFactor;
              py -= (dy / distance) * repelFactor;
            }
          }
        }

        dotPaint.color = dotColor.withValues(alpha: alpha);
        canvas.drawCircle(Offset(px, py), dotSize, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) {
    return oldDelegate.mousePos != mousePos || oldDelegate.time != time;
  }
}
