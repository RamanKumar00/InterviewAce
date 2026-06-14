import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class GlassmorphismCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blurAmount;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final Color? fillColor;
  final List<BoxShadow>? shadows;
  final double? width;
  final double? height;
  final Gradient? borderGradient;

  const GlassmorphismCard({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.blurAmount = 20,
    this.padding,
    this.borderColor,
    this.fillColor,
    this.shadows,
    this.width,
    this.height,
    this.borderGradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: shadows ??
            [
              BoxShadow(
                color: AppColors.purple.withValues(alpha: 0.1),
                blurRadius: 40,
                spreadRadius: 0,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: AppColors.cyan.withValues(alpha: 0.05),
                blurRadius: 60,
                spreadRadius: 0,
                offset: const Offset(0, -4),
              ),
            ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurAmount, sigmaY: blurAmount),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: fillColor ?? AppColors.glassFill,
              borderRadius: BorderRadius.circular(borderRadius),
              border: borderGradient != null
                  ? null
                  : Border.all(
                      color: borderColor ?? AppColors.glassBorder,
                      width: 1,
                    ),
            ),
            child: borderGradient != null
                ? _GradientBorder(
                    gradient: borderGradient!,
                    borderRadius: borderRadius,
                    child: Padding(
                      padding: padding ?? EdgeInsets.zero,
                      child: child,
                    ),
                  )
                : child,
          ),
        ),
      ),
    );
  }
}

class _GradientBorder extends StatelessWidget {
  final Gradient gradient;
  final double borderRadius;
  final Widget child;

  const _GradientBorder({
    required this.gradient,
    required this.borderRadius,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GradientBorderPainter(
        gradient: gradient,
        borderRadius: borderRadius,
        strokeWidth: 1.5,
      ),
      child: child,
    );
  }
}

class _GradientBorderPainter extends CustomPainter {
  final Gradient gradient;
  final double borderRadius;
  final double strokeWidth;

  _GradientBorderPainter({
    required this.gradient,
    required this.borderRadius,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));
    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Glow Container ───────────────────────────────────────────────────────────
class GlowContainer extends StatelessWidget {
  final Widget child;
  final Color glowColor;
  final double glowRadius;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;

  const GlowContainer({
    super.key,
    required this.child,
    this.glowColor = AppColors.purple,
    this.glowRadius = 30,
    this.borderRadius = 16,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: glowColor.withValues(alpha: 0.4),
            blurRadius: glowRadius,
            spreadRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }
}
