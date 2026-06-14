import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:interview_ace/core/services/interview_api_service.dart';
import 'package:interview_ace/features/interview/screens/interview_screen.dart';

class ResumeUploadScreen extends StatefulWidget {
  const ResumeUploadScreen({Key? key}) : super(key: key);

  @override
  State<ResumeUploadScreen> createState() => _ResumeUploadScreenState();
}

class _ResumeUploadScreenState extends State<ResumeUploadScreen> {
  bool _isUploading = false;
  String _statusMessage = 'Upload your Resume to start the AI Interview';

  Future<void> _pickAndUploadResume() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      File file = File(result.files.single.path!);
      
      setState(() {
        _isUploading = true;
        _statusMessage = 'Analyzing Resume...';
      });

      try {
        final analysisData = await InterviewApiService.uploadResume(file);
        
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => InterviewScreen(analysisData: analysisData),
          ),
        );
      } catch (e) {
        setState(() {
          _isUploading = false;
          _statusMessage = 'Failed to analyze resume. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('New Interview', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.description_outlined,
                size: 100,
                color: _isUploading ? const Color(0xFF00E5FF) : Colors.grey.shade600,
              ).animate(target: _isUploading ? 1 : 0)
               .shimmer(duration: 1.seconds, color: Colors.white)
               .scaleXY(end: 1.1, curve: Curves.easeInOut),
              
              const SizedBox(height: 32),
              
              Text(
                _statusMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              
              const SizedBox(height: 48),
              
              if (_isUploading)
                const CircularProgressIndicator(color: Color(0xFF00E5FF))
              else
                ElevatedButton(
                  onPressed: _pickAndUploadResume,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00E5FF),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Select PDF',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
