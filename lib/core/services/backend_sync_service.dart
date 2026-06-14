import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class BackendSyncService {
  // Replace with your actual Node.js API base URL
  static const String _baseUrl = 'http://127.0.0.1:3000/api';

  /// Syncs the authenticated user to the Node.js/MongoDB backend.
  static Future<bool> syncUserToBackend({
    required String supabaseUserId,
    required String email,
    required String name,
    required String role,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/user/create'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'supabaseId': supabaseUserId,
          'email': email,
          'name': name,
          'role': role,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('User successfully synced to backend.');
        return true;
      } else {
        debugPrint('Failed to sync user: ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('Error syncing user to backend: $e');
      return false;
    }
  }
}
