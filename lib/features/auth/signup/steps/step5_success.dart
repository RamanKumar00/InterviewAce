import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../../features/dashboard/dashboard_screen.dart';

class Step5Success extends StatefulWidget {
  final String userName;

  const Step5Success({super.key, required this.userName});

  @override
  State<Step5Success> createState() => _Step5SuccessState();
}

class _Step5SuccessState extends State<Step5Success>
    with TickerProviderStateMixin {
  late AnimationController _checkController;
  late Animation<double> _checkAnim;
  late AnimationController _burstController;
  late List<_ConfettiParticle> _particles;

  @override
  void initState() {
    super.initState();

    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _checkAnim = CurvedAnimation(
      parent: _checkController,
      curve: Curves.easeOut,
    );

    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    final rand = math.Random();
    _particles = List.generate(80, (_) {
      final angle = rand.nextDouble() * math.pi * 2;
      final speed = rand.nextDouble() * 3 + 1.5;
      return _ConfettiParticle(
        angle: angle,
        speed: speed,
        color: [
          AppColors.purple,
          AppColors.cyan,
          AppColors.blue,
          AppColors.purpleLight,
          AppColors.cyanLight,
          AppColors.success,
        ][rand.nextInt(6)],
        radius: rand.nextDouble() * 4 + 2,
      );
    });

    // Sequence: checkmark → burst
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        _checkController.forward();
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) _burstController.forward();
        });
      }
    });
  }

  @override
  void dispose() {
    _checkController.dispose();
    _burstController.dispose();
    super.dispose();
  }

  void _navigate() {
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => const DashboardScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.95, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOut),
              ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 700),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        final vGap = (h * 0.02).clamp(8.0, 24.0);

        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: h),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: vGap * 2),

              // Checkmark + burst
              Stack(
                alignment: Alignment.center,
                children: [
                  // Particle burst
                  AnimatedBuilder(
                    animation: _burstController,
                    builder: (context, child) {
                      return CustomPaint(
                        size: Size((h * 0.35).clamp(200.0, 280.0), (h * 0.35).clamp(200.0, 280.0)),
                        painter: _ConfettiPainter(
                          particles: _particles,
                          progress: _burstController.value,
                        ),
                      );
                    },
                  ),

                  // Outer glow circle
                  AnimatedBuilder(
                    animation: _checkController,
                    builder: (context, child) {
                      return Container(
                        width: (h * 0.16).clamp(100.0, 130.0) * _checkAnim.value,
                        height: (h * 0.16).clamp(100.0, 130.0) * _checkAnim.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const RadialGradient(
                            colors: [
                              AppColors.success,
                              Color(0xFF059669),
                              Colors.transparent,
                            ],
                            stops: [0.0, 0.5, 1.0],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.success
                                  .withValues(alpha: 0.5 * _checkAnim.value),
                              blurRadius: 40,
                              spreadRadius: 8,
                            ),
                          ],
                        ),
                        child: Center(
                          child: AnimatedBuilder(
                            animation: _checkAnim,
                            builder: (context, _) {
                              return CustomPaint(
                                size: const Size(60, 60),
                                painter: _CheckPainter(progress: _checkAnim.value),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),

              SizedBox(height: vGap * 1.5),

              // Main message
              ShaderMask(
                shaderCallback: (bounds) =>
                    AppColors.gradientPurpleCyan.createShader(bounds),
                child: Text(
                  'Your Interview Profile\nIs Ready!',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: (h * 0.035).clamp(22.0, 28.0),
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.8,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),
              )
                  .animate()
                  .fadeIn(delay: 600.ms, duration: 700.ms)
                  .slideY(begin: 0.2, curve: Curves.easeOut),

              SizedBox(height: vGap * 0.6),

              Text(
                widget.userName.isNotEmpty
                    ? "Welcome aboard, ${widget.userName.split(' ').first}! Your AI coach is ready."
                    : "Your AI interview coach is ready to help you succeed.",
                style: GoogleFonts.spaceGrotesk(
                  fontSize: (h * 0.018).clamp(13.0, 15.0),
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              )
                  .animate()
                  .fadeIn(delay: 900.ms, duration: 600.ms),

              SizedBox(height: vGap * 0.6),

              // Feature pills
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  const _FeaturePill('AI Mock Interviews', AppColors.purple),
                  const _FeaturePill('Skill Analysis', AppColors.cyan),
                  const _FeaturePill('Interview Strategy', AppColors.blue),
                ]
                    .asMap()
                    .entries
                    .map((e) => e.value
                        .animate(delay: Duration(milliseconds: 1100 + e.key * 100))
                        .fadeIn(duration: 400.ms)
                        .scale(
                            begin: const Offset(0, 0), curve: Curves.elasticOut))
                    .toList(),
              ),

              SizedBox(height: vGap * 3),

              // CTA
              SizedBox(
                height: (h * 0.065).clamp(44.0, 56.0),
                child: GradientButton(
                  label: 'Start Mock Interview',
                  icon: Icons.play_circle_outline_rounded,
                  onPressed: _navigate,
                  gradient: const LinearGradient(
                    colors: [AppColors.purple, AppColors.cyan],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  height: (h * 0.065).clamp(44.0, 56.0),
                )
                    .animate()
                    .fadeIn(delay: 1400.ms, duration: 600.ms)
                    .slideY(begin: 0.3, curve: Curves.easeOut),
              ),

              SizedBox(height: vGap),

              TextButton(
                onPressed: _navigate,
                child: Text(
                  'Explore dashboard first →',
                  style: GoogleFonts.spaceGrotesk(
                    color: AppColors.textMuted,
                    fontSize: (h * 0.016).clamp(12.0, 14.0),
                  ),
                ),
              ).animate().fadeIn(delay: 1600.ms),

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

// ─── Feature Pill ──────────────────────────────────────────────────────────────
class _FeaturePill extends StatelessWidget {
  final String label;
  final Color color;

  const _FeaturePill(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: GoogleFonts.spaceGrotesk(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

// ─── Checkmark Painter ────────────────────────────────────────────────────────
class _CheckPainter extends CustomPainter {
  final double progress;

  _CheckPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.15, size.height * 0.5)
      ..lineTo(size.width * 0.42, size.height * 0.72)
      ..lineTo(size.width * 0.85, size.height * 0.28);

    final metrics = path.computeMetrics().first;
    final drawn = metrics.extractPath(0, metrics.length * progress);
    canvas.drawPath(drawn, paint);
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.progress != progress;
}

// ─── Confetti Painter ─────────────────────────────────────────────────────────
class _ConfettiParticle {
  final double angle;
  final double speed;
  final Color color;
  final double radius;

  const _ConfettiParticle({
    required this.angle,
    required this.speed,
    required this.color,
    required this.radius,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;

  _ConfettiPainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    for (final p in particles) {
      final dist = p.speed * progress * 120;
      final x = center.dx + math.cos(p.angle) * dist;
      final y = center.dy + math.sin(p.angle) * dist;
      final opacity = (1 - progress).clamp(0.0, 1.0);

      final paint = Paint()
        ..color = p.color.withValues(alpha: opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

      canvas.drawCircle(Offset(x, y), p.radius * (1 - progress * 0.5), paint);
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.progress != progress;
}
