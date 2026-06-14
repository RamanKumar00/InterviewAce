import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/supabase_auth_service.dart';
import '../../../../core/services/backend_sync_service.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../login/widgets/ai_character_widget.dart';

class Step2OtpVerification extends StatefulWidget {
  final VoidCallback onNext;
  final String email;
  final String name;
  final String role; // passed down if already known, or empty

  const Step2OtpVerification({
    super.key,
    required this.onNext,
    required this.email,
    required this.name,
    this.role = 'Unknown',
  });

  @override
  State<Step2OtpVerification> createState() => _Step2OtpVerificationState();
}

class _Step2OtpVerificationState extends State<Step2OtpVerification> {
  CharacterState _characterState = CharacterState.waitingForOTP;
  final _authService = SupabaseAuthService();
  
  final TextEditingController _otpController = TextEditingController();
  final FocusNode _otpFocusNode = FocusNode();
  
  bool _isLoading = false;
  String? _errorMsg;
  
  Timer? _timer;
  int _countdown = 60;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
    
    _otpController.addListener(() {
      if (_otpController.text.length == 6) {
        // Auto verify when 6 digits entered
        _verifyOtp();
      } else {
        if (_characterState == CharacterState.error) {
          setState(() {
            _errorMsg = null;
            _characterState = CharacterState.waitingForOTP;
          });
        }
      }
      setState(() {});
    });
  }

  void _startTimer() {
    setState(() {
      _countdown = 60;
      _canResend = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        setState(() => _canResend = true);
        timer.cancel();
      }
    });
  }

  Future<void> _resendOtp() async {
    _startTimer();
    try {
      final auth = SupabaseAuthService();
      await auth.resendOtp(widget.email);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMsg = 'Failed to resend. Please check your email and try again.');
    }
  }

  Future<void> _verifyOtp() async {
    if (_otpController.text.length < 8) return;
    
    setState(() {
      _isLoading = true;
      _characterState = CharacterState.thinking;
      _errorMsg = null;
    });

    try {
      final response = await _authService.verifyOTP(widget.email, _otpController.text);
      
      final user = response.user;
      if (user != null) {
        await BackendSyncService.syncUserToBackend(
          supabaseUserId: user.id,
          email: widget.email,
          name: widget.name,
          role: widget.role,
        );
      }

      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _characterState = CharacterState.celebrating;
      });
      
      _otpFocusNode.unfocus();
      Future.delayed(const Duration(milliseconds: 1000), widget.onNext);
      
    } catch (e) {
      debugPrint('[AUTH ERROR] Verification Failed: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMsg = 'Invalid code. Please try again.';
        _characterState = CharacterState.error;
        _otpController.clear();
      });
      
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && _characterState == CharacterState.error) {
          setState(() => _characterState = CharacterState.waitingForOTP);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        final charSize = (h * 0.18).clamp(90.0, 150.0);
        final vGap = (h * 0.015).clamp(4.0, 16.0);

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

              AiCharacterWidget(state: _characterState, size: charSize)
                  .animate()
                  .fadeIn(duration: 500.ms)
                  .scale(begin: const Offset(0.7, 0.7), curve: Curves.elasticOut),

              SizedBox(height: vGap * 1.5),

              Text(
                'Verify your email',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: (h * 0.03).clamp(18.0, 24.0),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ).animate().fadeIn(delay: 200.ms),

              SizedBox(height: vGap * 0.5),

              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: (h * 0.016).clamp(12.0, 14.0),
                    color: AppColors.textSecondary,
                  ),
                  children: [
                    const TextSpan(text: "We've sent an 8-digit code to\n"),
                    TextSpan(
                      text: widget.email.isNotEmpty ? widget.email : 'your email',
                      style: const TextStyle(
                        color: AppColors.cyan,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 300.ms),

              const SizedBox(height: 8),
              
              TextButton(
                onPressed: () {
                  // Navigate back to Step 1
                  if (mounted) {
                    Navigator.of(context).pop();
                  }
                },
                child: Text(
                  'Change Email',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 13,
                    color: AppColors.cyan,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ).animate().fadeIn(delay: 400.ms),

              SizedBox(height: vGap * 1.5),

              // OTP Input Field
              Stack(
                alignment: Alignment.center,
                children: [
                  // Hidden real text field
                  Opacity(
                    opacity: 0.0,
                    child: TextField(
                      controller: _otpController,
                      focusNode: _otpFocusNode,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      maxLength: 8,
                      autofocus: true,
                    ),
                  ),
                  // Custom stylized boxes
                  GestureDetector(
                    onTap: () => _otpFocusNode.requestFocus(),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(8, (index) {
                        return _OtpBox(
                          index: index,
                          text: _otpController.text,
                          isFocused: _otpFocusNode.hasFocus && 
                            (_otpController.text.length == index || 
                            (_otpController.text.length == 8 && index == 7)),
                          hasError: _errorMsg != null,
                        ).animate().fadeIn(delay: Duration(milliseconds: 400 + index * 50)).scale();
                      }),
                    ),
                  ),
                ],
              ),

              if (_errorMsg != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    _errorMsg!,
                    style: GoogleFonts.spaceGrotesk(
                      color: AppColors.error,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ).animate().fadeIn().slideY(begin: -0.2),
                ),

              SizedBox(height: vGap * 2),

              SizedBox(
                height: (h * 0.065).clamp(44.0, 56.0),
                child: GradientButton(
                  label: 'Verify Code',
                  isLoading: _isLoading,
                  icon: Icons.check_circle_outline_rounded,
                  onPressed: _otpController.text.length == 8 && !_isLoading ? _verifyOtp : null,
                  height: (h * 0.065).clamp(44.0, 56.0),
                )
                    .animate()
                    .fadeIn(delay: 800.ms)
                    .slideY(begin: 0.2),
              ),

              SizedBox(height: vGap),

              TextButton(
                onPressed: _canResend ? _resendOtp : null,
                child: Text(
                  _canResend ? 'Resend Code' : 'Resend code in 00:${_countdown.toString().padLeft(2, '0')}',
                  style: GoogleFonts.spaceGrotesk(
                    color: _canResend ? AppColors.cyan : AppColors.textMuted,
                    fontSize: (h * 0.016).clamp(12.0, 14.0),
                    fontWeight: _canResend ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ).animate().fadeIn(delay: 900.ms),
              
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

class _OtpBox extends StatelessWidget {
  final int index;
  final String text;
  final bool isFocused;
  final bool hasError;

  const _OtpBox({
    required this.index,
    required this.text,
    required this.isFocused,
    required this.hasError,
  });

  @override
  Widget build(BuildContext context) {
    final String char = index < text.length ? text[index] : '';
    final bool hasChar = char.isNotEmpty;

    Color borderColor = AppColors.glassBorder;
    Color bgColor = AppColors.glassFill;
    List<BoxShadow> shadows = [];

    if (hasError) {
      borderColor = AppColors.error.withValues(alpha: 0.5);
      bgColor = AppColors.error.withValues(alpha: 0.1);
    } else if (isFocused) {
      borderColor = AppColors.cyan;
      bgColor = AppColors.cyan.withValues(alpha: 0.1);
      shadows = [
        BoxShadow(
          color: AppColors.cyan.withValues(alpha: 0.2),
          blurRadius: 8,
          spreadRadius: 0,
        )
      ];
    } else if (hasChar) {
      borderColor = AppColors.purple.withValues(alpha: 0.5);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 45,
      height: 55,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: isFocused ? 2 : 1),
        boxShadow: shadows,
      ),
      alignment: Alignment.center,
      child: Text(
        char,
        style: GoogleFonts.spaceGrotesk(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}
