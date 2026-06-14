import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_provider.dart';

class ProfileProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  final AuthProvider authProvider;
  
  bool _isLoading = true;
  String _username = '';
  String _targetRole = 'Software Engineer';
  int _readinessScore = 0;
  int _resumeScore = 0;
  List<String> _skills = [];

  ProfileProvider(this.authProvider) {
    // Listen to AuthProvider changes to reload profile
    authProvider.addListener(_onAuthChanged);
    _loadProfile();
  }

  bool get isLoading => _isLoading;
  String get username => _username;
  String get targetRole => _targetRole;
  int get readinessScore => _readinessScore;
  int get resumeScore => _resumeScore;
  List<String> get skills => _skills;

  void _onAuthChanged() {
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = authProvider.user;
    if (user == null) {
      _clearProfile();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      // First try to load from 'profiles' table
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (response != null) {
        _username = response['username'] ?? user.email?.split('@')[0] ?? 'User';
        _targetRole = response['target_role'] ?? 'Software Engineer';
        _readinessScore = response['readiness_score'] ?? 0;
        _resumeScore = response['resume_score'] ?? 0;
        _skills = List<String>.from(response['skills'] ?? []);
      } else {
        // Fallback for newly registered users without a profile yet
        _username = user.email?.split('@')[0] ?? 'User';
        _targetRole = 'Software Engineer';
        _readinessScore = 0;
        _resumeScore = 0;
        _skills = [];
      }
    } catch (e) {
      // On network error or missing table, use safe defaults
      _username = user.email?.split('@')[0] ?? 'User';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _clearProfile() {
    _username = '';
    _targetRole = '';
    _readinessScore = 0;
    _resumeScore = 0;
    _skills = [];
    _isLoading = false;
    notifyListeners();
  }

  // Allow updating the profile locally and to backend
  Future<void> updateProfile({String? username, String? targetRole}) async {
    if (authProvider.user == null) return;
    
    if (username != null) _username = username;
    if (targetRole != null) _targetRole = targetRole;
    notifyListeners();

    try {
      await _supabase.from('profiles').upsert({
        'id': authProvider.user!.id,
        'username': _username,
        'target_role': _targetRole,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Failed to save profile: $e');
    }
  }

  @override
  void dispose() {
    authProvider.removeListener(_onAuthChanged);
    super.dispose();
  }
}
