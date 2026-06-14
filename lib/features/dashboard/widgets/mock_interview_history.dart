import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/glassmorphism_card.dart';

class MockInterviewHistory extends StatelessWidget {
  const MockInterviewHistory({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Sessions',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        _buildHistoryCard(
          type: 'Technical (Frontend)',
          date: 'Oct 24, 2026',
          score: 88,
          strengths: ['React State', 'CSS Grid'],
          weaknesses: ['Performance Optimization'],
        ),
        _buildHistoryCard(
          type: 'Behavioral',
          date: 'Oct 22, 2026',
          score: 95,
          strengths: ['Leadership', 'Conflict Resolution'],
          weaknesses: [],
        ),
      ],
    );
  }

  Widget _buildHistoryCard({
    required String type,
    required String date,
    required int score,
    required List<String> strengths,
    required List<String> weaknesses,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: GlassmorphismCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  type,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  date,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: score >= 90 ? Colors.greenAccent.withValues(alpha: 0.1) : AppColors.cyan.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    score.toString(),
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: score >= 90 ? Colors.greenAccent : AppColors.cyan,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (strengths.isNotEmpty)
                        _buildTagRow('Strengths:', strengths, Colors.greenAccent),
                      if (weaknesses.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        _buildTagRow('Weaknesses:', weaknesses, Colors.orangeAccent),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTagRow(String label, List<String> tags, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 11,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            children: tags.map((t) => Text(
              t,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            )).toList(),
          ),
        ),
      ],
    );
  }
}
