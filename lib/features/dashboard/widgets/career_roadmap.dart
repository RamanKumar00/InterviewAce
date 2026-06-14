import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/glassmorphism_card.dart';

class CareerRoadmap extends StatelessWidget {
  const CareerRoadmap({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassmorphismCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Career Roadmap',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          _buildMilestone('Resume Passed ATS', isCompleted: true),
          _buildMilestone('Mastered State Management', isCompleted: true),
          _buildMilestone('Acing System Design Mock', isCurrent: true),
          _buildMilestone('Behavioral Leadership Fit', isFuture: true),
          _buildMilestone('Final Round Ready', isFuture: true, isLast: true),
        ],
      ),
    );
  }

  Widget _buildMilestone(String title, {bool isCompleted = false, bool isCurrent = false, bool isFuture = false, bool isLast = false}) {
    Color color;
    if (isCompleted) {
      color = Colors.greenAccent;
    } else if (isCurrent) {
      color = AppColors.cyan;
    } else {
      color = AppColors.glassBorder;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCurrent ? color : (isCompleted ? color.withValues(alpha: 0.2) : Colors.transparent),
                border: Border.all(color: color, width: 2),
                boxShadow: isCurrent ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 8)] : null,
              ),
              child: isCompleted ? const Icon(Icons.check, size: 10, color: Colors.greenAccent) : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 30,
                color: isCompleted ? Colors.greenAccent.withValues(alpha: 0.5) : AppColors.glassBorder,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Text(
          title,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 14,
            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
            color: isFuture ? AppColors.textMuted : Colors.white,
          ),
        ),
      ],
    );
  }
}
