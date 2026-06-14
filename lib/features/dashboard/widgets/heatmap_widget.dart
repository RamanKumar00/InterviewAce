import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/glassmorphism_card.dart';
import 'dart:math' as math;

class HeatmapWidget extends StatelessWidget {
  const HeatmapWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassmorphismCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Consistency Matrix',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Text(
                '14 Day Streak \uD83D\uDD25',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cyan,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 100,
            width: double.infinity,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _HeatmapPainter(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeatmapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const int cols = 20;
    const int rows = 5;
    const double spacing = 4.0;
    
    final double boxWidth = (size.width - (spacing * (cols - 1))) / cols;
    final double boxHeight = (size.height - (spacing * (rows - 1))) / rows;
    
    // Make them square if possible
    final double boxSize = math.min(boxWidth, boxHeight);
    
    final Paint paint = Paint()..style = PaintingStyle.fill;
    final math.Random random = math.Random(42); // Deterministic random for mock

    for (int col = 0; col < cols; col++) {
      for (int row = 0; row < rows; row++) {
        final double x = col * (boxSize + spacing);
        final double y = row * (boxSize + spacing);
        
        // Mock data logic: right side is more dense (recent)
        final double densityChance = (col / cols); 
        final double val = random.nextDouble();
        
        if (col > cols - 3) {
          paint.color = AppColors.cyan; // Recent active
        } else if (val < densityChance * 0.5) {
          paint.color = AppColors.cyan.withValues(alpha: 0.6);
        } else if (val < densityChance) {
          paint.color = AppColors.cyan.withValues(alpha: 0.3);
        } else {
          paint.color = AppColors.glassBorder;
        }

        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, boxSize, boxSize),
            const Radius.circular(2),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HeatmapPainter oldDelegate) => false;
}
