import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/profile_provider.dart';
import '../../../../shared/widgets/glassmorphism_card.dart';

class ReadinessHud extends StatelessWidget {
  const ReadinessHud({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final double progressRatio = profile.readinessScore / 100.0;

    return GlassmorphismCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Readiness HUD',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              // Left: Circular Progress Ring
              Expanded(
                flex: 4,
                child: Column(
                  children: [
                    SizedBox(
                      width: 120,
                      height: 120,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: progressRatio),
                            duration: const Duration(milliseconds: 1500),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) {
                              return RepaintBoundary(
                                child: CustomPaint(
                                  size: const Size(120, 120),
                                  painter: _ReadinessRingPainter(progress: value),
                                ),
                              );
                            },
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${profile.readinessScore}%',
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'Ready',
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: 12,
                                  color: AppColors.cyan,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.purple.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Top 12%',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 12,
                          color: AppColors.purple,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              
              // Right: Radar Chart
              Expanded(
                flex: 6,
                child: SizedBox(
                  height: 160,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _RadarChartPainter(
                        scores: [0.8, 0.6, 0.9, 0.85, 0.7],
                        labels: [
                          'Problem Solving',
                          'Communication',
                          'System Design',
                          'Technical',
                          'Culture Fit'
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReadinessRingPainter extends CustomPainter {
  final double progress;

  _ReadinessRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Background track
    final trackPaint = Paint()
      ..color = AppColors.glassBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    canvas.drawCircle(center, radius, trackPaint);

    // Gradient progress
    final progressPaint = Paint()
      ..shader = AppColors.gradientPurpleCyan.createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ReadinessRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _RadarChartPainter extends CustomPainter {
  final List<double> scores;
  final List<String> labels;

  _RadarChartPainter({required this.scores, required this.labels});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 20; // Padding for labels
    final int numPoints = scores.length;
    final double angleStep = (2 * math.pi) / numPoints;

    final gridPaint = Paint()
      ..color = AppColors.glassBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Draw background concentric polygons
    for (int i = 1; i <= 4; i++) {
      final path = Path();
      final r = radius * (i / 4);
      for (int j = 0; j < numPoints; j++) {
        final angle = -math.pi / 2 + j * angleStep;
        final x = center.dx + r * math.cos(angle);
        final y = center.dy + r * math.sin(angle);
        if (j == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    // Draw axes
    for (int j = 0; j < numPoints; j++) {
      final angle = -math.pi / 2 + j * angleStep;
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      canvas.drawLine(center, Offset(x, y), gridPaint);
      
      // Draw labels
      final labelX = center.dx + (radius + 15) * math.cos(angle);
      final labelY = center.dy + (radius + 15) * math.sin(angle);
      
      final textPainter = TextPainter(
        text: TextSpan(
          text: labels[j],
          style: GoogleFonts.spaceGrotesk(
            color: AppColors.textMuted,
            fontSize: 9,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(labelX - textPainter.width / 2, labelY - textPainter.height / 2),
      );
    }

    // Draw data polygon
    final dataPath = Path();
    for (int j = 0; j < numPoints; j++) {
      final angle = -math.pi / 2 + j * angleStep;
      final r = radius * scores[j];
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (j == 0) {
        dataPath.moveTo(x, y);
      } else {
        dataPath.lineTo(x, y);
      }
    }
    dataPath.close();

    final fillPaint = Paint()
      ..color = AppColors.cyan.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;
    
    final borderPaint = Paint()
      ..color = AppColors.cyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawPath(dataPath, fillPaint);
    canvas.drawPath(dataPath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _RadarChartPainter oldDelegate) {
    return false; // Static drawing for now
  }
}
