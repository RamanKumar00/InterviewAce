import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/glassmorphism_card.dart';

class CompanyPrep extends StatelessWidget {
  const CompanyPrep({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Target Company Prep',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 140,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildCompanyCard('Google', FontAwesomeIcons.google, 'Hard', ['Graphs', 'DP', 'System Scale']),
              _buildCompanyCard('Amazon', FontAwesomeIcons.amazon, 'Medium', ['Leadership Principles', 'Trees']),
              _buildCompanyCard('Microsoft', FontAwesomeIcons.microsoft, 'Medium', ['System Design', 'Strings']),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCompanyCard(String name, dynamic icon, String difficulty, List<String> focus) {
    Color difficultyColor = difficulty == 'Hard' ? Colors.redAccent : Colors.orangeAccent;
    
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 16),
      child: GlassmorphismCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    FaIcon(icon, color: Colors.white, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      name,
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                Text(
                  difficulty,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: difficultyColor,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              'Focus Areas',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 11,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: focus.map((f) => Text(
                f,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 11,
                  color: AppColors.cyan,
                  fontWeight: FontWeight.w500,
                ),
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
