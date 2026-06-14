import 'dart:math' as math;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/glassmorphism_card.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../../shared/widgets/ai_orb.dart';
import '../../../auth/login/widgets/ai_character_widget.dart';

const _sampleSkills = [
  ('Flutter', AppColors.cyan),
  ('Node.js', AppColors.success),
  ('MongoDB', AppColors.success),
  ('FastAPI', AppColors.purple),
  ('Docker', AppColors.blue),
  ('React', AppColors.blueLight),
  ('Python', AppColors.cyanLight),
  ('Firebase', AppColors.warning),
];

class Step3ResumeUpload extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;
  final ValueChanged<String?> onFileSelected;

  const Step3ResumeUpload({
    super.key,
    required this.onNext,
    required this.onBack,
    required this.onFileSelected,
  });

  @override
  State<Step3ResumeUpload> createState() => _Step3ResumeUploadState();
}

class _Step3ResumeUploadState extends State<Step3ResumeUpload>
    with TickerProviderStateMixin {
  String? _fileName;
  bool _isScanning = false;
  bool _scanComplete = false;
  List<int> _visibleSkills = [];
  CharacterState _charState = CharacterState.idle;

  late AnimationController _resumeFloatController;
  late Animation<double> _resumeFloatAnim;
  late AnimationController _resumeRiseController;
  late Animation<double> _resumeRiseAnim;

  @override
  void initState() {
    super.initState();
    _resumeFloatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);
    _resumeFloatAnim = Tween<double>(begin: -6, end: 6).animate(
      CurvedAnimation(parent: _resumeFloatController, curve: Curves.easeInOut),
    );

    _resumeRiseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _resumeRiseAnim = Tween<double>(begin: 0, end: -30).animate(
      CurvedAnimation(parent: _resumeRiseController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _resumeFloatController.dispose();
    _resumeRiseController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );

    if (result != null) {
      final name = result.files.single.name;
      widget.onFileSelected(name);
      setState(() {
        _fileName = name;
        _isScanning = false;
        _scanComplete = false;
        _visibleSkills = [];
        _charState = CharacterState.idle;
      });

      // Begin scan sequence
      await Future.delayed(const Duration(milliseconds: 500));
      _resumeRiseController.forward();
      setState(() {
        _isScanning = true;
        _charState = CharacterState.scanning;
      });

      // Reveal skills one by one
      for (int i = 0; i < _sampleSkills.length; i++) {
        await Future.delayed(const Duration(milliseconds: 350));
        if (mounted) setState(() => _visibleSkills.add(i));
      }

      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        setState(() {
          _isScanning = false;
          _scanComplete = true;
          _charState = CharacterState.happy;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        final charSize = (h * 0.15).clamp(80.0, 120.0);
        final vGap = (h * 0.015).clamp(4.0, 16.0);
        final dropHeight = (h * 0.22).clamp(120.0, 180.0);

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
              AiCharacterWidget(state: _charState, size: charSize)
                  .animate()
                  .fadeIn(duration: 500.ms)
                  .scale(begin: const Offset(0.7, 0.7), curve: Curves.elasticOut),

              SizedBox(height: vGap),

              Text(
                'Upload Your Resume',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: (h * 0.03).clamp(18.0, 24.0),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ).animate().fadeIn(delay: 200.ms),

              SizedBox(height: vGap * 0.3),

              Text(
                "I'll extract your skills and personalize your prep.",
                style: GoogleFonts.spaceGrotesk(
                  fontSize: (h * 0.016).clamp(12.0, 14.0),
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: 300.ms),

              SizedBox(height: vGap * 1.5),

              // Drop zone or resume card
              SizedBox(
                height: dropHeight,
                child: _fileName == null
                    ? _DropZone(onTap: _pickFile)
                        .animate()
                        .fadeIn(delay: 400.ms)
                        .slideY(begin: 0.1)
                    : _ScannableResume(
                        fileName: _fileName!,
                        floatAnim: _resumeFloatAnim,
                        riseAnim: _resumeRiseAnim,
                        isScanning: _isScanning,
                        isComplete: _scanComplete,
                      ).animate().fadeIn(duration: 500.ms).scale(
                          begin: const Offset(0.8, 0.8), curve: Curves.elasticOut),
              ),

              SizedBox(height: vGap * 1.2),

              // Skill chips container
              SizedBox(
                height: (h * 0.15).clamp(80.0, 120.0),
                child: _visibleSkills.isNotEmpty
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Skills detected',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: (h * 0.014).clamp(11.0, 13.0),
                              color: AppColors.textMuted,
                              letterSpacing: 1,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: vGap * 0.8),
                          Expanded(
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.center,
                                children: _visibleSkills
                                    .map((i) => _SkillChip(
                                          skill: _sampleSkills[i].$1,
                                          color: _sampleSkills[i].$2,
                                        )
                                            .animate()
                                            .fadeIn(duration: 400.ms)
                                            .scale(
                                                begin: const Offset(0, 0),
                                                curve: Curves.elasticOut))
                                    .toList(),
                              ),
                            ),
                          ),
                        ],
                      )
                    : const SizedBox(),
              ),

              SizedBox(height: vGap),

              SizedBox(
                height: (h * 0.065).clamp(44.0, 56.0),
                child: _scanComplete
                    ? GradientButton(
                        label: 'Continue',
                        icon: Icons.auto_awesome,
                        onPressed: widget.onNext,
                        height: (h * 0.065).clamp(44.0, 56.0),
                      )
                          .animate()
                          .fadeIn(duration: 500.ms)
                          .scale(begin: const Offset(0.9, 0.9), curve: Curves.elasticOut)
                    : _fileName == null
                        ? Center(
                            child: TextButton(
                              onPressed: widget.onNext,
                              child: Text(
                                'Skip for now →',
                                style: GoogleFonts.spaceGrotesk(
                                  color: AppColors.textMuted,
                                  fontSize: (h * 0.016).clamp(12.0, 14.0),
                                ),
                              ),
                            ),
                          )
                        : const SizedBox(),
              ),

              SizedBox(height: vGap * 0.5),

              TextButton.icon(
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back, size: 16, color: AppColors.textMuted),
                label: Text(
                  'Back',
                  style: GoogleFonts.spaceGrotesk(
                    color: AppColors.textMuted,
                    fontSize: (h * 0.016).clamp(12.0, 14.0),
                  ),
                ),
              ),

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

// ─── Drop Zone ────────────────────────────────────────────────────────────────
class _DropZone extends StatefulWidget {
  final VoidCallback onTap;
  const _DropZone({required this.onTap});

  @override
  State<_DropZone> createState() => _DropZoneState();
}

class _DropZoneState extends State<_DropZone>
    with SingleTickerProviderStateMixin {
  late AnimationController _dashController;
  late Animation<double> _dashAnim;

  @override
  void initState() {
    super.initState();
    _dashController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _dashAnim =
        Tween<double>(begin: 0, end: 1).animate(_dashController);
  }

  @override
  void dispose() {
    _dashController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _dashAnim,
        builder: (context, child) {
          return CustomPaint(
            painter: _DashedBorderPainter(
              progress: _dashAnim.value,
              color: AppColors.purple.withValues(alpha: 0.6),
              borderRadius: 20,
            ),
            child: child,
          );
        },
        child: Container(
          width: double.infinity,
          height: 180,
          decoration: BoxDecoration(
            color: AppColors.glassFill,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.purple.withValues(alpha: 0.1),
                  border: Border.all(
                    color: AppColors.purple.withValues(alpha: 0.4),
                  ),
                ),
                child: const Icon(
                  Icons.upload_file_outlined,
                  color: AppColors.purple,
                  size: 28,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Drop your resume here',
                style: GoogleFonts.spaceGrotesk(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'or tap to browse — PDF, DOC, DOCX',
                style: GoogleFonts.spaceGrotesk(
                  color: AppColors.textMuted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double borderRadius;

  _DashedBorderPainter({
    required this.progress,
    required this.color,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(borderRadius),
    );

    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics().first;
    final totalLength = metrics.length;
    const dashLength = 12.0;
    const gapLength = 8.0;
    final offset = progress * (dashLength + gapLength);

    double d = offset;
    while (d < totalLength) {
      final start = d % totalLength;
      final end = math.min(start + dashLength, totalLength);
      final pathSegment = metrics.extractPath(start, end);
      canvas.drawPath(pathSegment, paint);
      d += dashLength + gapLength;
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.progress != progress;
}

// ─── Scannable Resume Card ────────────────────────────────────────────────────
class _ScannableResume extends StatelessWidget {
  final String fileName;
  final Animation<double> floatAnim;
  final Animation<double> riseAnim;
  final bool isScanning;
  final bool isComplete;

  const _ScannableResume({
    required this.fileName,
    required this.floatAnim,
    required this.riseAnim,
    required this.isScanning,
    required this.isComplete,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([floatAnim, riseAnim]),
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, floatAnim.value + riseAnim.value),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Resume card
              GlassmorphismCard(
                padding: const EdgeInsets.all(20),
                borderRadius: 20,
                borderGradient: isComplete
                    ? AppColors.gradientPurpleCyan
                    : AppColors.gradientPurpleBlue,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: AppColors.error.withValues(alpha: 0.15),
                            border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.4),
                            ),
                          ),
                          child: const Icon(
                            Icons.picture_as_pdf_outlined,
                            color: AppColors.error,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fileName,
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                isComplete
                                    ? '✓ Scan complete'
                                    : isScanning
                                        ? 'Scanning...'
                                        : 'Ready to scan',
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: 12,
                                  color: isComplete
                                      ? AppColors.success
                                      : AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isComplete)
                          const Icon(Icons.check_circle_outline,
                              color: AppColors.success, size: 22),
                      ],
                    ),

                    // Scan lines (decorative)
                    const SizedBox(height: 16),
                    ...List.generate(
                        4,
                        (i) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: AnimatedContainer(
                                duration: Duration(milliseconds: 300 + i * 100),
                                height: 8,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color: isComplete
                                      ? AppColors.glassFill
                                      : AppColors.glassFill,
                                  gradient: isComplete
                                      ? LinearGradient(colors: [
                                          AppColors.purple.withValues(alpha: 0.3),
                                          AppColors.cyan.withValues(alpha: 0.3),
                                        ])
                                      : null,
                                ),
                                child: const SizedBox(
                                    width: double.infinity),
                              ),
                            )),
                  ],
                ),
              ),

              // Scanning beam overlay
              if (isScanning)
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: ScanningBeam(
                      width: double.infinity,
                      height: 180,
                      isActive: isScanning,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ─── Skill Chip ───────────────────────────────────────────────────────────────
class _SkillChip extends StatelessWidget {
  final String skill;
  final Color color;

  const _SkillChip({required this.skill, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.2),
            blurRadius: 10,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Text(
        skill,
        style: GoogleFonts.spaceGrotesk(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: color,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
