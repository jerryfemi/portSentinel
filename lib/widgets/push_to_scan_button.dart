import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class PushToScanButton extends StatefulWidget {
  final VoidCallback onPressed;

  const PushToScanButton({super.key, required this.onPressed});

  @override
  State<PushToScanButton> createState() => _PushToScanButtonState();
}

class _PushToScanButtonState extends State<PushToScanButton> with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOutCirc,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              // The outer metallic/dark rim
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF2A2D34),
                  Color(0xFF141518),
                ],
              ),
              boxShadow: [
                // Outer drop shadow (raised feel)
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.8),
                  blurRadius: 20,
                  spreadRadius: 5,
                  offset: const Offset(0, 10),
                ),
                // Inner rim highlight
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.05),
                  blurRadius: 2,
                  spreadRadius: 1,
                  offset: const Offset(0, -1),
                ),
                // Ambient glow from the button
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: _isPressed ? 0.3 : 0.15),
                  blurRadius: 30,
                  spreadRadius: 2,
                )
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  // The inner pressed area
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF0F1012),
                      Color(0xFF1A1C20),
                    ],
                  ),
                  boxShadow: [
                    // Inner shadow effect
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.9),
                      blurRadius: 10,
                      spreadRadius: 2,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final pulse = _pulseController.value;
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.power_settings_new_rounded,
                          size: 64,
                          color: AppColors.accent.withValues(alpha: 0.6 + (pulse * 0.4)),
                          shadows: [
                            Shadow(
                              color: AppColors.accent,
                              blurRadius: 10.0 + (pulse * 15.0),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'START SCAN',
                          style: AppTextStyles.h2.copyWith(
                            color: AppColors.accent.withValues(alpha: 0.8 + (pulse * 0.2)),
                            letterSpacing: 2.0,
                            fontSize: 16,
                            shadows: [
                              Shadow(
                                color: AppColors.accent,
                                blurRadius: 5.0 + (pulse * 10.0),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
