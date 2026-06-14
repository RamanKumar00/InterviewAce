import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/particles_canvas.dart';
import 'steps/step1_welcome.dart';
import 'steps/step2_otp_verification.dart';
import 'steps/step2_role_selection.dart';
import 'steps/step3_resume_upload.dart';
import 'steps/step4_profile_generation.dart';
import 'steps/step5_success.dart';

class SignupFlowScreen extends StatefulWidget {
  const SignupFlowScreen({super.key});

  @override
  State<SignupFlowScreen> createState() => _SignupFlowScreenState();
}

class _SignupFlowScreenState extends State<SignupFlowScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  final int _totalSteps = 6;

  // Form data
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = '';
  String? _resumeFileName;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 600;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ParticlesCanvas(
        child: SafeArea(
          child: Column(
            children: [
              // ── Top bar ────────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    // Back / close
                    if (_currentStep == 0)
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close,
                          color: AppColors.textMuted,
                        ),
                      )
                    else if (_currentStep < 5)
                      IconButton(
                        onPressed: _prevStep,
                        icon: const Icon(
                          Icons.arrow_back,
                          color: AppColors.textMuted,
                        ),
                      )
                    else
                      const SizedBox(width: 48),

                    const Expanded(child: SizedBox()),

                    // Brand
                    ShaderMask(
                      shaderCallback: (bounds) =>
                          AppColors.gradientPurpleCyan.createShader(bounds),
                      child: Text(
                        'InterviewAce',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    const Expanded(child: SizedBox()),

                    // Empty space to balance the back button and keep title centered
                    const SizedBox(width: 48),
                  ],
                ),
              ),



              // ── Page view ─────────────────────────────────────────────────
              Expanded(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isWide ? 560 : double.infinity,
                  ),
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      // Step 1
                      Step1Welcome(
                        onNext: _nextStep,
                        nameController: _nameController,
                        emailController: _emailController,
                        passwordController: _passwordController,
                      ),

                      // Step 2
                      Step2OtpVerification(
                        onNext: _nextStep,
                        email: _emailController.text.trim(),
                        name: _nameController.text.trim(),
                        role: _selectedRole,
                      ),

                      // Step 3
                      Step2RoleSelection(
                        onNext: _nextStep,
                        onBack: _prevStep,
                        onRoleSelected: (role) =>
                            setState(() => _selectedRole = role),
                      ),

                      // Step 4
                      Step3ResumeUpload(
                        onNext: _nextStep,
                        onBack: _prevStep,
                        onFileSelected: (fileName) =>
                            setState(() => _resumeFileName = fileName),
                      ),

                      // Step 5
                      Step4ProfileGeneration(
                        onNext: _nextStep,
                      ),

                      // Step 6
                      Step5Success(
                        userName: _nameController.text,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Step Indicator ───────────────────────────────────────────────────────────
class _StepIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const _StepIndicator({
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (i) {
        final isCompleted = i < currentStep;
        final isActive = i == currentStep;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              height: 3,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: isCompleted
                    ? AppColors.gradientPurpleCyan
                    : isActive
                        ? const LinearGradient(
                            colors: [AppColors.purple, AppColors.purpleLight])
                        : null,
                color: isCompleted || isActive
                    ? null
                    : AppColors.glassBorder,
                boxShadow: isActive || isCompleted
                    ? [
                        BoxShadow(
                          color: AppColors.purple.withValues(alpha: 0.5),
                          blurRadius: 6,
                        )
                      ]
                    : [],
              ),
            ),
          ),
        );
      }),
    );
  }
}
