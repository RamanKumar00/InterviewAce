import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/glassmorphism_card.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../../shared/widgets/neon_text_field.dart';
import '../../../../core/services/supabase_auth_service.dart';
import '../../../../core/services/backend_sync_service.dart';
import '../../login/widgets/ai_character_widget.dart';

class Step1Welcome extends StatefulWidget {
  final VoidCallback onNext;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;

  const Step1Welcome({
    super.key,
    required this.onNext,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
  });

  @override
  State<Step1Welcome> createState() => _Step1WelcomeState();
}

class _Step1WelcomeState extends State<Step1Welcome> {
  CharacterState _characterState = CharacterState.waving;
  bool _obscurePassword = true;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  bool _isLoading = false;
  final _authService = SupabaseAuthService();

  @override
  void initState() {
    super.initState();
    // Animate greet
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _characterState = CharacterState.waving);
    });
  }

  bool _validate() {
    bool valid = true;
    setState(() {
      _nameError = null;
      _emailError = null;
      _passwordError = null;
    });

    if (widget.nameController.text.trim().isEmpty) {
      setState(() => _nameError = 'Please enter your name');
      valid = false;
    }
    if (!widget.emailController.text.contains('@')) {
      setState(() => _emailError = 'Enter a valid email');
      valid = false;
    }
    if (widget.passwordController.text.length < 6) {
      setState(() => _passwordError = 'Minimum 6 characters');
      valid = false;
    }

    if (!valid) setState(() => _characterState = CharacterState.confused);
    return valid;
  }

  Future<void> _handleContinue() async {
    if (!_validate()) return;

    setState(() {
      _isLoading = true;
      _characterState = CharacterState.thinking;
    });

    try {
      await _authService.signUpWithEmail(
        widget.emailController.text.trim(),
        widget.passwordController.text,
        widget.nameController.text.trim(),
      );

      debugPrint('[AUTH] Email Sent Successfully');
      debugPrint('[AUTH DEBUG] OTP Requested for: ${widget.emailController.text.trim()}');

      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _characterState = CharacterState.happy;
        _emailError = null;
      });
      
      // Move to Step 2 (OTP Verification) ONLY on success
      Future.delayed(const Duration(milliseconds: 400), widget.onNext);
    } catch (e) {
      debugPrint('[AUTH ERROR] Email Delivery Failed: $e');
      if (!mounted) return;
      
      String parsedError = 'Unable to send verification code. Please try again.';
      if (e is AuthException) {
        parsedError = e.message;
        if (parsedError.startsWith('{') && parsedError.contains('"message"')) {
          try {
            final json = jsonDecode(parsedError);
            parsedError = json['message'] ?? parsedError;
          } catch (_) {}
        }
      }

      setState(() {
        _isLoading = false;
        _characterState = CharacterState.error;
        _emailError = parsedError;
      });
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) setState(() => _characterState = CharacterState.idle);
      });
    }
  }

  Future<void> _handleGoogleSignup() async {
    setState(() {
      _isLoading = true;
      _characterState = CharacterState.thinking;
    });

    try {
      final response = await _authService.signInWithGoogle();
      if (response == null) {
        setState(() {
          _isLoading = false;
          _characterState = CharacterState.idle;
        });
        return;
      }

      if (!mounted) return;

      final user = response.user;
      if (user != null) {
        await BackendSyncService.syncUserToBackend(
          supabaseUserId: user.id,
          email: user.email ?? '',
          name: user.userMetadata?['full_name'] ?? 'User',
          role: 'Unknown',
        );
      }

      setState(() {
        _isLoading = false;
        _characterState = CharacterState.happy;
      });
      
      // For Google Auth, email is already verified, we can skip OTP and go to Step 3 (Role)
      // Since widget.onNext goes to Step 2 (OTP), we actually might need a way to skip.
      // But for now, we will just call widget.onNext, or ideally, we should have a callback
      // to jump to role selection. To keep it simple, we'll let it go to the next step,
      // or we can add a new callback `onSkipOTP`.
      
      // For this plan, we'll just call onNext which goes to OTP, but if they already auth'd with Google,
      // the OTP logic shouldn't apply. We should add `widget.onGoogleSuccess` to jump to Step 3.
      // We will handle that in signup_flow_screen.dart.
      
      Future.delayed(const Duration(milliseconds: 400), widget.onNext);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _characterState = CharacterState.error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        final charSize = (h * 0.18).clamp(90.0, 150.0);
        final vGap = (h * 0.015).clamp(4.0, 16.0);
        final cardPad = (h * 0.02).clamp(12.0, 24.0);

        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: h),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
              SizedBox(height: vGap),

              // Character
              AiCharacterWidget(state: _characterState, size: charSize)
                  .animate()
                  .fadeIn(duration: 700.ms)
                  .scale(begin: const Offset(0.6, 0.6), curve: Curves.elasticOut),

              SizedBox(height: vGap),

              // Typewriter greeting
              _TypewriterText(
                text: 'Welcome, Future Engineer!',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: (h * 0.026).clamp(16.0, 22.0),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ).animate().fadeIn(delay: 400.ms),

              SizedBox(height: vGap * 0.4),

              _TypewriterText(
                text: "Let's prepare your interview profile.",
                delay: 1200,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: (h * 0.016).clamp(12.0, 14.0),
                  color: AppColors.textSecondary,
                ),
              ).animate().fadeIn(delay: 600.ms),

              SizedBox(height: vGap * 1.5),

              GlassmorphismCard(
                padding: EdgeInsets.all(cardPad),
                borderRadius: 24,
                borderGradient: AppColors.gradientPurpleCyan,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    NeonTextField(
                      label: 'Full Name',
                      hint: 'John Doe',
                      controller: widget.nameController,
                      errorText: _nameError,
                      onFocus: () =>
                          setState(() => _characterState = CharacterState.lookingAtEmail),
                      onUnfocus: () =>
                          setState(() => _characterState = CharacterState.waving),
                      prefixIcon: const Icon(
                        Icons.person_outline,
                        color: AppColors.textMuted,
                        size: 18,
                      ),
                    ).animate().fadeIn(delay: 800.ms).slideX(begin: -0.1),
                    SizedBox(height: vGap * 0.8),
                    NeonTextField(
                      label: 'Email address',
                      hint: 'you@example.com',
                      controller: widget.emailController,
                      keyboardType: TextInputType.emailAddress,
                      errorText: _emailError,
                      onFocus: () =>
                          setState(() => _characterState = CharacterState.lookingAtEmail),
                      onUnfocus: () =>
                          setState(() => _characterState = CharacterState.waving),
                      prefixIcon: const Icon(
                        Icons.alternate_email,
                        color: AppColors.textMuted,
                        size: 18,
                      ),
                    ).animate().fadeIn(delay: 900.ms).slideX(begin: -0.1),
                    SizedBox(height: vGap * 0.8),
                    NeonTextField(
                      label: 'Password',
                      controller: widget.passwordController,
                      isPassword: true,
                      obscureText: _obscurePassword,
                      errorText: _passwordError,
                      onFocus: () =>
                          setState(() => _characterState = CharacterState.coveringEyes),
                      onUnfocus: () =>
                          setState(() => _characterState = CharacterState.waving),
                      onPasswordToggle: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: AppColors.textMuted,
                        size: 18,
                      ),
                    ).animate().fadeIn(delay: 1000.ms).slideX(begin: -0.1),
                    SizedBox(height: vGap * 1.2),
                    GradientButton(
                      label: 'Continue',
                      isLoading: _isLoading,
                      height: (h * 0.065).clamp(44.0, 56.0),
                      icon: Icons.arrow_forward_rounded,
                      onPressed: _isLoading ? null : _handleContinue,
                    ).animate().fadeIn(delay: 1100.ms).slideY(begin: 0.2),
                    
                    SizedBox(height: vGap * 0.4),

                    Row(
                      children: [
                        const Expanded(child: Divider(color: AppColors.glassBorder)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'OR',
                            style: GoogleFonts.spaceGrotesk(
                              color: AppColors.textMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider(color: AppColors.glassBorder)),
                      ],
                    ).animate().fadeIn(delay: 1200.ms),

                    SizedBox(height: vGap * 0.4),

                    SizedBox(
                      height: (h * 0.065).clamp(44.0, 56.0),
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _isLoading ? null : _handleGoogleSignup,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.glassBorder),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          backgroundColor: Colors.white.withValues(alpha: 0.03),
                        ),
                        icon: const Icon(Icons.g_mobiledata_rounded, 
                            size: 28, color: Colors.white),
                        label: Text(
                          'Continue with Google',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: 1300.ms).slideY(begin: 0.2),
                  ],
                ),
              ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.1),

              SizedBox(height: vGap),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─── Typewriter Text ──────────────────────────────────────────────────────────
class _TypewriterText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final int delay;

  const _TypewriterText({
    required this.text,
    required this.style,
    this.delay = 0,
  });

  @override
  State<_TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<_TypewriterText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  String _displayed = '';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.text.length * 40),
    );

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.forward();
    });

    _controller.addListener(() {
      final chars = (_controller.value * widget.text.length).round();
      if (mounted) {
        setState(() => _displayed = widget.text.substring(0, chars));
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(_displayed, style: widget.style, textAlign: TextAlign.center);
  }
}
