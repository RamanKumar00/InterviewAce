import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';

class AiInsightsFeed extends StatelessWidget {
  const AiInsightsFeed({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'AI Observations',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        _buildFeedItem(
          icon: Icons.trending_up,
          color: Colors.greenAccent,
          title: 'System Design Improved',
          time: '2 hours ago',
          desc: 'You successfully answered 3 load balancing questions correctly. Readiness increased by 4%.',
        ),
        _buildFeedItem(
          icon: Icons.warning_amber_rounded,
          color: Colors.orangeAccent,
          title: 'Weakness Detected',
          time: 'Yesterday',
          desc: 'You hesitated on Big-O notation during the last technical mock. Recommended a review session.',
        ),
        _buildFeedItem(
          icon: Icons.check_circle_outline,
          color: AppColors.cyan,
          title: 'Resume Optimized',
          time: '2 days ago',
          desc: 'ATS score improved from 72% to 85% after incorporating suggested action verbs.',
        ),
      ],
    );
  }

  Widget _buildFeedItem({
    required IconData icon,
    required Color color,
    required String title,
    required String time,
    required String desc,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      time,
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.4,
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
