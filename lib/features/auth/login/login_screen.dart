import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/glassmorphism_card.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/neon_text_field.dart';
import '../../../shared/widgets/particles_canvas.dart';
import '../../../core/services/supabase_auth_service.dart';
import '../../../core/services/backend_sync_service.dart';
import '../../dashboard/dashboard_screen.dart';
import '../signup/signup_flow_screen.dart';
import 'widgets/ai_character_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  CharacterState _characterState = CharacterState.idle;
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _emailError;
  String? _passwordError;
  NeonFieldState _emailFieldState = NeonFieldState.idle;
  NeonFieldState _passwordFieldState = NeonFieldState.idle;
  
  final _authService = SupabaseAuthService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _characterState = CharacterState.waving);
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) setState(() => _characterState = CharacterState.idle);
        });
      });
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onEmailFocus() => setState(() {
        _characterState = CharacterState.lookingAtEmail;
        _emailFieldState = NeonFieldState.focused;
      });

  void _onEmailUnfocus() => setState(() {
        _characterState = CharacterState.idle;
        _emailFieldState = NeonFieldState.idle;
      });

  void _onPasswordFocus() => setState(() {
        _characterState = CharacterState.coveringEyes;
        _passwordFieldState = NeonFieldState.focused;
      });

  void _onPasswordUnfocus() => setState(() {
        _characterState = CharacterState.idle;
        _passwordFieldState = NeonFieldState.idle;
      });

  bool _validate() {
    bool valid = true;
    setState(() {
      _emailError = null;
      _passwordError = null;
      _emailFieldState = NeonFieldState.idle;
      _passwordFieldState = NeonFieldState.idle;
    });
    if (!_emailController.text.contains('@')) {
      setState(() {
        _emailError = 'Enter a valid email';
        _emailFieldState = NeonFieldState.error;
      });
      valid = false;
    }
    if (_passwordController.text.length < 6) {
      setState(() {
        _passwordError = 'Min 6 characters';
        _passwordFieldState = NeonFieldState.error;
      });
      valid = false;
    }
    return valid;
  }

  Future<void> _handleLogin() async {
    if (!_validate()) {
      setState(() => _characterState = CharacterState.confused);
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => _characterState = CharacterState.idle);
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _characterState = CharacterState.idle;
    });

    try {
      await _authService.signInWithEmail(
        _emailController.text.trim(),
        _passwordController.text,
      );
      
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _characterState = CharacterState.celebrating;
        _emailFieldState = NeonFieldState.success;
        _passwordFieldState = NeonFieldState.success;
      });
      await Future.delayed(const Duration(milliseconds: 1000));
      if (!mounted) return;
      _navigateToDashboard();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _characterState = CharacterState.error;
        _emailError = 'Login failed. Check credentials.';
        _emailFieldState = NeonFieldState.error;
        _passwordFieldState = NeonFieldState.error;
      });
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) setState(() => _characterState = CharacterState.idle);
      });
    }
  }

  Future<void> _handleGoogleLogin() async {
    setState(() {
      _isLoading = true;
      _characterState = CharacterState.thinking;
    });

    try {
      final response = await _authService.signInWithGoogle();
      if (response == null) {
        // User canceled
        setState(() {
          _isLoading = false;
          _characterState = CharacterState.idle;
        });
        return;
      }

      if (!mounted) return;
      
      // Sync to backend
      final user = response.user;
      if (user != null) {
        await BackendSyncService.syncUserToBackend(
          supabaseUserId: user.id,
          email: user.email ?? '',
          name: user.userMetadata?['full_name'] ?? 'User',
          role: 'Unknown', // Need to fetch or determine
        );
      }

      setState(() {
        _isLoading = false;
        _characterState = CharacterState.celebrating;
      });
      await Future.delayed(const Duration(milliseconds: 1000));
      if (!mounted) return;
      _navigateToDashboard();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _characterState = CharacterState.error;
      });
    }
  }

  void _navigateToDashboard() {
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, a, __) => const DashboardScreen(),
      transitionsBuilder: (_, a, __, child) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: a, curve: Curves.easeOut)),
          child: child,
        ),
      ),
      transitionDuration: const Duration(milliseconds: 600),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 700;
    final maxW = isWide ? 460.0 : size.width;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: ParticlesCanvas(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final h = constraints.maxHeight;
              final charSize = (h * 0.19).clamp(90.0, 160.0);
              final vGap = (h * 0.018).clamp(6.0, 20.0);
              final cardPad = (h * 0.022).clamp(14.0, 24.0);

              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Center(
                      child: SizedBox(
                        width: maxW,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                        // ── Brand ──────────────────────────────────────────
                        _buildBrand(charSize * 0.22)
                            .animate()
                            .fadeIn(duration: 600.ms)
                            .slideY(begin: -0.3, curve: Curves.easeOut),

                        SizedBox(height: vGap),

                        // ── AI Character ───────────────────────────────────
                        Hero(
                          tag: 'ai_character',
                          child: AiCharacterWidget(
                            state: _characterState,
                            size: charSize,
                          ),
                        )
                            .animate()
                            .fadeIn(delay: 300.ms, duration: 700.ms)
                            .scale(
                              begin: const Offset(0.7, 0.7),
                              curve: Curves.elasticOut,
                            ),

                        SizedBox(height: vGap * 0.4),

                        // ── Character label ────────────────────────────────
                        _buildCharacterLabel()
                            .animate()
                            .fadeIn(delay: 600.ms, duration: 500.ms),

                        SizedBox(height: vGap),

                        // ── Auth Card ──────────────────────────────────────
                        GlassmorphismCard(
                          padding: EdgeInsets.all(cardPad),
                          borderRadius: 24,
                          borderGradient: AppColors.gradientPurpleCyan,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome back',
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: (h * 0.028).clamp(16.0, 24.0),
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              SizedBox(height: vGap * 0.3),
                              Text(
                                'Sign in to continue your interview prep.',
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              SizedBox(height: vGap),
                              NeonTextField(
                                label: 'Email',
                                hint: 'you@example.com',
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                onFocus: _onEmailFocus,
                                onUnfocus: _onEmailUnfocus,
                                errorText: _emailError,
                                fieldState: _emailFieldState,
                                prefixIcon: const Icon(
                                  Icons.alternate_email,
                                  color: AppColors.textMuted,
                                  size: 18,
                                ),
                              ).animate().fadeIn(delay: 700.ms).slideX(begin: -0.08),

                              SizedBox(height: vGap * 0.7),

                              NeonTextField(
                                label: 'Password',
                                controller: _passwordController,
                                isPassword: true,
                                obscureText: _obscurePassword,
                                onFocus: _onPasswordFocus,
                                onUnfocus: _onPasswordUnfocus,
                                errorText: _passwordError,
                                fieldState: _passwordFieldState,
                                prefixIcon: const Icon(
                                  Icons.lock_outline,
                                  color: AppColors.textMuted,
                                  size: 18,
                                ),
                                onPasswordToggle: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                              ).animate().fadeIn(delay: 800.ms).slideX(begin: -0.08),

                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 4, horizontal: 0),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () {},
                                  child: Text(
                                    'Forgot password?',
                                    style: GoogleFonts.spaceGrotesk(
                                      color: AppColors.cyan,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),

                              GradientButton(
                                label: 'Sign In',
                                isLoading: _isLoading,
                                onPressed: _isLoading ? null : _handleLogin,
                                icon: Icons.arrow_forward_rounded,
                                height: (h * 0.065).clamp(44.0, 56.0),
                              )
                                  .animate()
                                  .fadeIn(delay: 900.ms)
                                  .slideY(begin: 0.2),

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
                              ).animate().fadeIn(delay: 1000.ms),

                              SizedBox(height: vGap * 0.4),

                              SizedBox(
                                height: (h * 0.065).clamp(44.0, 56.0),
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: _isLoading ? null : _handleGoogleLogin,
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
                              ).animate().fadeIn(delay: 1100.ms).slideY(begin: 0.2),

                              SizedBox(height: vGap * 0.6),

                              Center(
                                child: GestureDetector(
                                  onTap: () => Navigator.of(context).push(
                                    PageRouteBuilder(
                                      pageBuilder: (_, a, __) =>
                                          const SignupFlowScreen(),
                                      transitionsBuilder: (_, a, __, child) =>
                                          FadeTransition(
                                              opacity: a, child: child),
                                      transitionDuration:
                                          const Duration(milliseconds: 400),
                                    ),
                                  ),
                                  child: RichText(
                                    text: TextSpan(
                                      text: "Don't have an account? ",
                                      style: GoogleFonts.spaceGrotesk(
                                        color: AppColors.textSecondary,
                                        fontSize: 13,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: 'Create one',
                                          style: GoogleFonts.spaceGrotesk(
                                            color: AppColors.cyan,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                            .animate()
                            .fadeIn(delay: 500.ms, duration: 700.ms)
                            .slideY(begin: 0.08, curve: Curves.easeOut),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
          ),
        ),
      ),
    );
  }

  Widget _buildBrand(double iconSize) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: iconSize * 1.8,
            height: iconSize * 1.8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.gradientPurpleCyan,
              boxShadow: [
                BoxShadow(
                  color: AppColors.purple.withValues(alpha: 0.5),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Icon(Icons.psychology_alt,
                color: Colors.white, size: iconSize * 1.1),
          ),
          const SizedBox(width: 10),
          ShaderMask(
            shaderCallback: (bounds) =>
                AppColors.gradientPurpleCyan.createShader(bounds),
            child: Text(
              'InterviewAce',
              style: GoogleFonts.spaceGrotesk(
                fontSize: iconSize * 1.6,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCharacterLabel() {
    String label;
    Color color;
    switch (_characterState) {
      case CharacterState.lookingAtEmail:
        label = 'Tracking your email...';
        color = AppColors.cyan;
        break;
      case CharacterState.coveringEyes:
        label = 'Not looking, promise!';
        color = AppColors.purple;
        break;
      case CharacterState.confused:
        label = 'Hmm, check your details';
        color = AppColors.warning;
        break;
      case CharacterState.celebrating:
        label = 'Welcome back!';
        color = AppColors.success;
        break;
      case CharacterState.waving:
        label = 'Hello! Sign in to continue.';
        color = AppColors.cyan;
        break;
      default:
        label = 'Your AI Interview Coach';
        color = AppColors.textMuted;
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Text(
        label,
        key: ValueKey(label),
        style: GoogleFonts.spaceGrotesk(
          fontSize: 12,
          color: color,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
