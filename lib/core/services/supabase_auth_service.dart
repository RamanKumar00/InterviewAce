import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

class SupabaseAuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Sign up with Email to trigger OTP
  Future<void> signUpWithEmail(String email, String password, String name) async {
    debugPrint('[AUTH] Signup Started for: $email');
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': name},
    );

    // Supabase silently succeeds if email is already registered.
    // If it's a new registration, identities should not be empty.
    if (response.user != null && response.user!.identities != null && response.user!.identities!.isEmpty) {
      debugPrint('[AUTH ERROR] Email already registered (Silent Failure caught)');
      throw const AuthException('User already registered. Please login instead.');
    }
    
    debugPrint('[AUTH] OTP Request Sent');
  }

  // Resend OTP
  Future<void> resendOtp(String email) async {
    debugPrint('[AUTH] Resending OTP to: $email');
    await _supabase.auth.resend(
      type: OtpType.signup,
      email: email,
    );
  }

  // Verify the 6-digit OTP
  Future<AuthResponse> verifyOTP(String email, String token) async {
    return await _supabase.auth.verifyOTP(
      email: email,
      token: token,
      type: OtpType.signup,
    );
  }

  // Sign in with Email and Password
  Future<AuthResponse> signInWithEmail(String email, String password) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // Sign in with Google
  Future<AuthResponse?> signInWithGoogle() async {
    // Required for Android/iOS Google Sign In
    // Replace webClientId with your actual Web Client ID from Google Cloud Console
    const webClientId = '475875575304-f9g9t2glbmg2vvq3u81fb4inqqqjnq2j.apps.googleusercontent.com';
    
    // Replace iosClientId with your actual iOS Client ID from Google Cloud Console
    // const iosClientId = 'YOUR_IOS_CLIENT_ID';

    if (kIsWeb) {
      // On Flutter Web, Supabase handles Google OAuth directly via redirect
      await _supabase.auth.signInWithOAuth(
        OAuthProvider.google,
      );
      // We return null here because the browser will redirect. 
      // The session will be captured when the page reloads.
      return null;
    }

    final googleSignIn = GoogleSignIn.instance;
    await googleSignIn.initialize(
      clientId: webClientId,
      serverClientId: webClientId,
    );

    GoogleSignInAccount? googleUser;
    try {
      googleUser = await googleSignIn.authenticate();
    } catch (e) {
      print('=== GOOGLE SIGN IN ERROR ===');
      print(e.toString());
      print('============================');
      return null; // User canceled the sign-in or failed
    }

    final googleAuth = googleUser.authentication;
    final idToken = googleAuth.idToken;

    if (idToken == null) {
      throw 'Missing Google ID Token';
    }

    return await _supabase.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
    );
  }

  // Sign out
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // Get current user ID
  String? get currentUserId => _supabase.auth.currentUser?.id;

  // Stream of auth state changes
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;
}
