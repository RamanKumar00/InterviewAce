import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class InterviewApiService {
  // Use 10.0.2.2 for Android Emulator, localhost for iOS/Web/Desktop
  static final String baseUrl = Platform.isAndroid ? 'http://10.0.2.2:8000/api' : 'http://localhost:8000/api';

  static Future<Map<String, dynamic>> uploadResume(File pdfFile) async {
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/resume/process'));
    request.files.add(await http.MultipartFile.fromPath('file', pdfFile.path));

    var response = await request.send();
    if (response.statusCode == 200) {
      var responseData = await response.stream.bytesToString();
      return json.decode(responseData);
    } else {
      throw Exception('Failed to process resume');
    }
  }

  static Future<Map<String, dynamic>> evaluateAnswers(String predictedRole, List<Map<String, String>> answers) async {
    var response = await http.post(
      Uri.parse('$baseUrl/interview/evaluate'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'predicted_role': predictedRole,
        'answers': answers,
      }),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to evaluate answers');
    }
  }

  static Future<List<dynamic>> generateMoreQuestions(
    String predictedRole, 
    List<String> resumeSkills, 
    List<String> missingSkills, 
    List<String> alreadyAsked
  ) async {
    var response = await http.post(
      Uri.parse('$baseUrl/interview/generate-more'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'predicted_role': predictedRole,
        'resume_skills': resumeSkills,
        'missing_skills': missingSkills,
        'already_asked_questions': alreadyAsked,
      }),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to generate more questions');
    }
  }
}
