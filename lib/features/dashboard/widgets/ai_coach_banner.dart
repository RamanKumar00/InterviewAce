import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/glassmorphism_card.dart';
import '../../auth/login/widgets/ai_character_widget.dart';

class AiCoachBanner extends StatelessWidget {
  const AiCoachBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassmorphismCard(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          const SizedBox(
            width: 80,
            height: 80,
            child: AiCharacterWidget(
              state: CharacterState.celebrating,
              size: 80,
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Insight',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cyan,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '"I noticed you struggled with System Design scaling concepts yesterday. Should we do a quick 10-minute drill on Load Balancers today?"',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 16,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildActionButton('Start Drill', AppColors.cyan),
                    const SizedBox(width: 12),
                    _buildActionButton('Maybe Later', AppColors.surface, border: true),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String text, Color color, {bool border = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: border ? Colors.transparent : color.withValues(alpha: 0.2),
        border: border ? Border.all(color: AppColors.glassBorder) : Border.all(color: color.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: GoogleFonts.spaceGrotesk(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: border ? Colors.white : color,
        ),
      ),
    );
  }
}
