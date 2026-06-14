import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/ai_orb.dart';

class _ProgressStep {
  final String label;
  final IconData icon;
  bool isDone = false;

  _ProgressStep({
    required this.label,
    required this.icon,
  });
}

class Step4ProfileGeneration extends StatefulWidget {
  final VoidCallback onNext;

  const Step4ProfileGeneration({super.key, required this.onNext});

  @override
  State<Step4ProfileGeneration> createState() => _Step4ProfileGenerationState();
}

class _Step4ProfileGenerationState extends State<Step4ProfileGeneration>
    with TickerProviderStateMixin {
  late AnimationController _nodeController;
  final List<_ProgressStep> _steps = [
    _ProgressStep(label: 'Parsing Resume', icon: Icons.description_outlined),
    _ProgressStep(label: 'Extracting Skills', icon: Icons.psychology_outlined),
    _ProgressStep(label: 'Analyzing Experience', icon: Icons.analytics_outlined),
    _ProgressStep(
        label: 'Preparing Interview Strategy', icon: Icons.flag_outlined),
  ];

  int _currentStep = -1;

  @override
  void initState() {
    super.initState();
    _nodeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _runSteps();
  }

  Future<void> _runSteps() async {
    for (int i = 0; i < _steps.length; i++) {
      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      setState(() => _currentStep = i);
      await Future.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      setState(() => _steps[i].isDone = true);
    }

    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) widget.onNext();
  }

  @override
  void dispose() {
    _nodeController.dispose();
    super.dispose();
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
              SizedBox(height: vGap),

              // Neural network visualization
              SizedBox(
                height: (h * 0.18).clamp(100.0, 160.0),
                child: _NeuralNetworkViz(controller: _nodeController)
                    .animate()
                    .fadeIn(duration: 800.ms),
              ),

              SizedBox(height: vGap * 1.2),

              // AI Orb
              const AiOrb(
                size: 80,
                label: 'ANALYZING',
              )
                  .animate()
                  .fadeIn(delay: 300.ms, duration: 600.ms)
                  .scale(begin: const Offset(0.5, 0.5), curve: Curves.elasticOut),

              SizedBox(height: vGap * 1.2),

              Text(
                'Building your\ninterview profile...',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: (h * 0.03).clamp(18.0, 24.0),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: 400.ms),

              SizedBox(height: vGap * 1.5),

              // Progress steps
              ..._steps.asMap().entries.map((entry) {
                final i = entry.key;
                final step = entry.value;
                final isActive = _currentStep == i;
                final isDone = step.isDone;

                return Padding(
                  padding: EdgeInsets.only(bottom: (h * 0.015).clamp(8.0, 14.0)),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDone
                            ? AppColors.success.withValues(alpha: 0.5)
                            : isActive
                                ? AppColors.cyan.withValues(alpha: 0.5)
                                : AppColors.glassBorder,
                        width: 1.5,
                      ),
                      color: isDone
                          ? AppColors.success.withValues(alpha: 0.08)
                          : isActive
                              ? AppColors.cyan.withValues(alpha: 0.08)
                              : AppColors.glassFill,
                      boxShadow: isActive || isDone
                          ? [
                              BoxShadow(
                                color: (isDone ? AppColors.success : AppColors.cyan)
                                    .withValues(alpha: 0.2),
                                blurRadius: 16,
                                spreadRadius: 0,
                              )
                            ]
                          : [],
                    ),
                    child: Row(
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: isDone
                              ? const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.success,
                                  size: 22,
                                  key: ValueKey('done'),
                                )
                                  .animate()
                                  .scale(curve: Curves.elasticOut)
                              : isActive
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        color: AppColors.cyan,
                                        strokeWidth: 2,
                                        key: ValueKey('loading'),
                                      ),
                                    )
                                  : Icon(
                                      step.icon,
                                      color: AppColors.textMuted,
                                      size: 22,
                                      key: const ValueKey('idle'),
                                    ),
                        ),
                        const SizedBox(width: 14),
                        Text(
                          step.label,
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: (h * 0.018).clamp(13.0, 15.0),
                            fontWeight: isActive || isDone
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: isDone
                                ? AppColors.success
                                : isActive
                                    ? AppColors.textPrimary
                                    : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  )
                      .animate(delay: Duration(milliseconds: 300 + i * 150))
                      .fadeIn(duration: 400.ms)
                      .slideX(begin: -0.1),
                );
              }),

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

// ─── Neural Network Visualization ─────────────────────────────────────────────
class _NeuralNetworkViz extends StatelessWidget {
  final AnimationController controller;

  const _NeuralNetworkViz({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(280, 140),
          painter: _NeuralVizPainter(animValue: controller.value),
        );
      },
    );
  }
}

class _NeuralVizPainter extends CustomPainter {
  final double animValue;

  _NeuralVizPainter({required this.animValue});

  @override
  void paint(Canvas canvas, Size size) {
    final rand = math.Random(42);

    // Layer positions
    final layers = [
      [Offset(20, size.height * 0.3), Offset(20, size.height * 0.7)],
      [
        Offset(size.width * 0.33, size.height * 0.15),
        Offset(size.width * 0.33, size.height * 0.5),
        Offset(size.width * 0.33, size.height * 0.85),
      ],
      [
        Offset(size.width * 0.66, size.height * 0.25),
        Offset(size.width * 0.66, size.height * 0.75),
      ],
      [Offset(size.width - 20, size.height * 0.5)],
    ];

    // Draw connections
    for (int l = 0; l < layers.length - 1; l++) {
      for (final from in layers[l]) {
        for (final to in layers[l + 1]) {
          final pulseFactor = (animValue + rand.nextDouble()) % 1.0;
          final opacity = 0.15 + 0.35 * math.sin(pulseFactor * math.pi);
          final linePaint = Paint()
            ..shader = LinearGradient(
              colors: [
                AppColors.purple.withValues(alpha: opacity),
                AppColors.cyan.withValues(alpha: opacity),
              ],
            ).createShader(Rect.fromPoints(from, to))
            ..strokeWidth = 1
            ..style = PaintingStyle.stroke;
          canvas.drawLine(from, to, linePaint);

          // Moving dot on connection
          final dotProgress = (animValue * 2 + rand.nextDouble()) % 1.0;
          final dotX = from.dx + (to.dx - from.dx) * dotProgress;
          final dotY = from.dy + (to.dy - from.dy) * dotProgress;
          canvas.drawCircle(
            Offset(dotX, dotY),
            2,
            Paint()
              ..color = AppColors.cyan.withValues(alpha: opacity * 2)
              ..maskFilter =
                  const MaskFilter.blur(BlurStyle.normal, 3),
          );
        }
      }
    }

    // Draw nodes
    for (final layer in layers) {
      for (final node in layer) {
        // Glow
        canvas.drawCircle(
          node,
          10,
          Paint()
            ..color = AppColors.purple.withValues(alpha: 0.15)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
        );
        // Node
        canvas.drawCircle(
          node,
          6,
          Paint()
            ..shader = const RadialGradient(
              colors: [AppColors.cyan, AppColors.purple],
            ).createShader(Rect.fromCircle(center: node, radius: 6)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_NeuralVizPainter old) =>
      old.animValue != animValue;
}
