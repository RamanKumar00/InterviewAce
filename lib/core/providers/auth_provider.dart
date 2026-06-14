import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  User? _user;
  late final StreamSubscription<AuthState> _authStateSubscription;

  AuthProvider() {
    // Initialize with current session
    _user = _supabase.auth.currentUser;
    
    // Listen to ongoing state changes
    _authStateSubscription = _supabase.auth.onAuthStateChange.listen((data) {
      final AuthChangeEvent event = data.event;
      final Session? session = data.session;

      _user = session?.user;
      notifyListeners();
    });
  }

  bool get isLoggedIn => _user != null;
  User? get user => _user;
  String? get userId => _user?.id;
  String? get email => _user?.email;

  Future<void> logout() async {
    await _supabase.auth.signOut();
  }

  @override
  void dispose() {
    _authStateSubscription.cancel();
    super.dispose();
  }
}
