import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/glassmorphism_card.dart';

class TodayMissionCard extends StatelessWidget {
  const TodayMissionCard({super.key});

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
                "Today's Mission",
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  gradient: AppColors.gradientPurpleCyan,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Reward: +3 Readiness',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildMissionItem(title: 'Complete Technical Mock', isDone: true),
          const SizedBox(height: 12),
          _buildMissionItem(title: 'Review Resume Feedback', isDone: true),
          const SizedBox(height: 12),
          _buildMissionItem(title: 'Practice System Design', isDone: false),
        ],
      ),
    );
  }

  Widget _buildMissionItem({required String title, required bool isDone}) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDone ? AppColors.cyan.withValues(alpha: 0.2) : Colors.transparent,
            border: Border.all(
              color: isDone ? AppColors.cyan : AppColors.glassBorder,
              width: 1.5,
            ),
          ),
          child: isDone
              ? const Icon(Icons.check, size: 14, color: AppColors.cyan)
              : null,
        ),
        const SizedBox(width: 16),
        Text(
          title,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: isDone ? AppColors.textSecondary : Colors.white,
            decoration: isDone ? TextDecoration.lineThrough : null,
          ),
        ),
      ],
    );
  }
}
