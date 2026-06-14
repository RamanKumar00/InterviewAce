import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../auth/login/widgets/ai_character_widget.dart';

class FloatingAiOrb extends StatelessWidget {
  final bool isDesktop;

  const FloatingAiOrb({super.key, this.isDesktop = true});

  @override
  Widget build(BuildContext context) {
    if (isDesktop) {
      return _buildDockedOrb();
    } else {
      // Mobile floating action button style
      return Container(); // Will be implemented in the layout stack later
    }
  }

  Widget _buildDockedOrb() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 60,
            height: 60,
            child: AiCharacterWidget(
              state: CharacterState.idle,
              size: 60,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'InterviewAce Engine',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  'Status: Online & Ready',
                  style: TextStyle(
                    color: AppColors.cyan,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
