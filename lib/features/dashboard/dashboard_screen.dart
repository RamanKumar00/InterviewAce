import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/particles_canvas.dart';

import 'widgets/dashboard_header.dart';
import 'widgets/readiness_hud.dart';
import 'widgets/resume_intelligence.dart';
import 'widgets/ai_insights_feed.dart';
import 'widgets/today_mission_card.dart';
import 'widgets/ai_coach_banner.dart';
import 'widgets/action_grid.dart';
import 'widgets/knowledge_universe.dart';
import 'widgets/career_roadmap.dart';
import 'widgets/company_prep.dart';
import 'widgets/heatmap_widget.dart';
import 'widgets/mock_interview_history.dart';
import 'widgets/floating_ai_orb.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ParticlesCanvas(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final bool isDesktop = constraints.maxWidth > 1024;
              final bool isTablet = constraints.maxWidth > 600 && constraints.maxWidth <= 1024;

              if (isDesktop) {
                return _buildDesktopLayout(constraints);
              } else if (isTablet) {
                return _buildTabletLayout(constraints);
              } else {
                return _buildMobileLayout(constraints);
              }
            },
          ),
        ),
      ),
      floatingActionButton: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth <= 1024) {
            // Floating Orb on Mobile/Tablet
            return const FloatingAiOrb(isDesktop: false);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildDesktopLayout(BoxConstraints constraints) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Column (Main Content)
        const Expanded(
          flex: 7,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DashboardHeader(),
                SizedBox(height: 32),
                ReadinessHud(),
                SizedBox(height: 32),
                ActionGrid(),
                SizedBox(height: 32),
                ResumeIntelligence(),
                SizedBox(height: 32),
                KnowledgeUniverse(),
                SizedBox(height: 32),
                CareerRoadmap(),
                SizedBox(height: 32),
                CompanyPrep(),
                SizedBox(height: 48), // Padding
              ],
            ),
          ),
        ),
        // Right Column (AI Insights & History)
        Container(
          width: 380, // Fixed width for sidebar on desktop
          decoration: const BoxDecoration(
            border: Border(left: BorderSide(color: AppColors.glassBorder)),
            color: AppColors.surface,
          ),
          child: const SingleChildScrollView(
            padding: EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FloatingAiOrb(isDesktop: true),
                SizedBox(height: 24),
                AiCoachBanner(),
                SizedBox(height: 24),
                TodayMissionCard(),
                SizedBox(height: 24),
                HeatmapWidget(),
                SizedBox(height: 32),
                AiInsightsFeed(),
                SizedBox(height: 32),
                MockInterviewHistory(),
                SizedBox(height: 48), // Padding
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabletLayout(BoxConstraints constraints) {
    return const SingleChildScrollView(
      padding: EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardHeader(),
          SizedBox(height: 32),
          AiCoachBanner(),
          SizedBox(height: 32),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    ReadinessHud(),
                    SizedBox(height: 24),
                    ActionGrid(),
                  ],
                ),
              ),
              SizedBox(width: 24),
              Expanded(
                child: Column(
                  children: [
                    TodayMissionCard(),
                    SizedBox(height: 24),
                    ResumeIntelligence(),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 32),
          KnowledgeUniverse(),
          SizedBox(height: 32),
          CareerRoadmap(),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(BoxConstraints constraints) {
    return const SingleChildScrollView(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardHeader(),
          SizedBox(height: 24),
          AiCoachBanner(),
          SizedBox(height: 24),
          ReadinessHud(),
          SizedBox(height: 24),
          TodayMissionCard(),
          SizedBox(height: 24),
          ActionGrid(),
          SizedBox(height: 24),
          ResumeIntelligence(),
          SizedBox(height: 24),
          KnowledgeUniverse(),
          SizedBox(height: 24),
          AiInsightsFeed(),
          SizedBox(height: 24),
          CareerRoadmap(),
          SizedBox(height: 24),
          CompanyPrep(),
          SizedBox(height: 24),
          HeatmapWidget(),
          SizedBox(height: 24),
          MockInterviewHistory(),
          SizedBox(height: 80), // Padding for floating action button
        ],
      ),
    );
  }
}
