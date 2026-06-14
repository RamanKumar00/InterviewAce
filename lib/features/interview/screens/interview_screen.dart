import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:interview_ace/core/services/interview_api_service.dart';
import 'package:interview_ace/features/interview/screens/results_screen.dart';

class InterviewScreen extends StatefulWidget {
  final Map<String, dynamic> analysisData;

  const InterviewScreen({Key? key, required this.analysisData}) : super(key: key);

  @override
  State<InterviewScreen> createState() => _InterviewScreenState();
}

class _InterviewScreenState extends State<InterviewScreen> {
  late List<dynamic> _questions;
  final List<Map<String, String>> _answers = [];
  int _currentIndex = 0;
  final TextEditingController _answerController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _questions = List.from(widget.analysisData['generated_questions'] ?? []);
  }

  void _submitAnswer() {
    if (_answerController.text.trim().isEmpty) return;

    _answers.add({
      'question': _questions[_currentIndex]['question'],
      'user_answer': _answerController.text.trim(),
    });

    _answerController.clear();

    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      _showDecisionModal();
    }
  }

  void _showDecisionModal() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      backgroundColor: const Color(0xFF1D2136),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.stars_rounded, color: Color(0xFFFFD700), size: 64),
              const SizedBox(height: 16),
              const Text(
                'Great Job!',
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'You have completed this round. Do you want to answer more questions to challenge yourself, or finish the interview and get your results?',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _finishInterview();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.grey),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Finish & Evaluate'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _generateMoreQuestions();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00E5FF),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('5 More Questions'),
                    ),
                  ),
                ],
              )
            ],
          ),
        );
      },
    );
  }

  Future<void> _generateMoreQuestions() async {
    setState(() => _isLoading = true);
    
    try {
      final role = widget.analysisData['role_prediction']['predicted_role'];
      final resumeSkills = List<String>.from(widget.analysisData['extraction']['skills']);
      final missingSkills = List<String>.from(widget.analysisData['skill_gap']['missing_skills']);
      final alreadyAsked = _questions.map((q) => q['question'].toString()).toList();

      final newQuestions = await InterviewApiService.generateMoreQuestions(role, resumeSkills, missingSkills, alreadyAsked);
      
      setState(() {
        _questions.addAll(newQuestions);
        _currentIndex++;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to generate more questions.')));
    }
  }

  Future<void> _finishInterview() async {
    setState(() => _isLoading = true);

    try {
      final role = widget.analysisData['role_prediction']['predicted_role'];
      final evaluation = await InterviewApiService.evaluateAnswers(role, _answers);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ResultsScreen(
            analysisData: widget.analysisData,
            evaluationData: evaluation,
          ),
        ),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to evaluate answers.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) return const Scaffold(backgroundColor: Color(0xFF0A0E21));

    final currentQ = _questions[_currentIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Question ${_currentIndex + 1} of ${_questions.length}', style: const TextStyle(color: Colors.white70)),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00E5FF)))
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00E5FF).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.5)),
                    ),
                    child: Text(
                      currentQ['category'] ?? 'Technical',
                      style: const TextStyle(color: Color(0xFF00E5FF), fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ).animate().fadeIn().slideY(),
                  
                  const SizedBox(height: 24),
                  
                  Text(
                    currentQ['question'] ?? '',
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600, height: 1.4),
                  ).animate().fadeIn(delay: 200.ms),
                  
                  const Spacer(),
                  
                  TextField(
                    controller: _answerController,
                    maxLines: 6,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Type your answer here...',
                      hintStyle: TextStyle(color: Colors.grey.shade600),
                      filled: true,
                      fillColor: const Color(0xFF1D2136),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFF00E5FF)),
                      ),
                    ),
                  ).animate().fadeIn(delay: 400.ms),
                  
                  const SizedBox(height: 24),
                  
                  ElevatedButton(
                    onPressed: _submitAnswer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00E5FF),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Submit Answer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ).animate().fadeIn(delay: 500.ms),
                  
                  const SizedBox(height: 16),
                ],
              ),
            ),
    );
  }
}
