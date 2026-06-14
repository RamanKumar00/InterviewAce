import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ResultsScreen extends StatelessWidget {
  final Map<String, dynamic> analysisData;
  final Map<String, dynamic> evaluationData;

  const ResultsScreen({
    Key? key,
    required this.analysisData,
    required this.evaluationData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final atsScore = analysisData['ats_score']['total_score'] ?? 0;
    final role = analysisData['role_prediction']['predicted_role'] ?? 'Unknown Role';
    final interviewScore = evaluationData['overall_score'] ?? 0;
    final detailedFeedback = List<dynamic>.from(evaluationData['detailed_feedback'] ?? []);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Interview Results', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Score Cards
            Row(
              children: [
                Expanded(child: _buildScoreCard('ATS Score', atsScore, const Color(0xFF00E5FF))),
                const SizedBox(width: 16),
                Expanded(child: _buildScoreCard('Interview', interviewScore, const Color(0xFFFF007F))),
              ],
            ).animate().fadeIn().slideY(begin: 0.2),

            const SizedBox(height: 32),

            // Predicted Role
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1D2136),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text('AI Predicted Role', style: TextStyle(color: Colors.grey, fontSize: 14)),
                  const SizedBox(height: 8),
                  Text(
                    role,
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 200.ms),

            const SizedBox(height: 32),
            const Text('Detailed Feedback', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            // Feedback List
            ...detailedFeedback.map((feedback) => Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1D2136),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          feedback['question'] ?? '',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${feedback['score_out_of_10']}/10',
                          style: const TextStyle(color: Color(0xFFFFD700), fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('Feedback:', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  Text(
                    feedback['feedback'] ?? '',
                    style: const TextStyle(color: Colors.white70, height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  const Text('How to improve:', style: TextStyle(color: Color(0xFF00E5FF), fontSize: 12)),
                  Text(
                    feedback['improved_answer'] ?? '',
                    style: const TextStyle(color: Colors.white70, height: 1.4),
                  ),
                ],
              ),
            )).toList().animate().fadeIn(delay: 400.ms),
            
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00E5FF),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Back to Dashboard', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreCard(String title, int score, Color color) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1D2136),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 2),
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Text(
            score.toString(),
            style: TextStyle(color: color, fontSize: 42, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
