import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

// ─── AI Orb Widget ────────────────────────────────────────────────────────────
class AiOrb extends StatefulWidget {
  final double size;
  final bool isPulsing;
  final Color primaryColor;
  final Color secondaryColor;
  final String? label;

  const AiOrb({
    super.key,
    this.size = 120,
    this.isPulsing = true,
    this.primaryColor = AppColors.purple,
    this.secondaryColor = AppColors.cyan,
    this.label,
  });

  @override
  State<AiOrb> createState() => _AiOrbState();
}

class _AiOrbState extends State<AiOrb> with TickerProviderStateMixin {
  late AnimationController _breathController;
  late AnimationController _rotationController;
  late AnimationController _pulseController;
  late Animation<double> _breathAnim;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _breathAnim = Tween<double>(begin: 0.92, end: 1.05).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
    );

    _pulseAnim = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _breathController.dispose();
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: Listenable.merge(
              [_breathController, _rotationController, _pulseController]),
          builder: (context, child) {
            return Stack(
              alignment: Alignment.center,
              children: [
                // Outer glow ring
                Container(
                  width: widget.size * 1.8,
                  height: widget.size * 1.8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: widget.primaryColor
                            .withValues(alpha: 0.15 * _pulseAnim.value),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                ),
                // Rotating ring
                Transform.rotate(
                  angle: _rotationController.value * 2 * math.pi,
                  child: CustomPaint(
                    size: Size(widget.size * 1.4, widget.size * 1.4),
                    painter: _OrbRingPainter(
                      color1: widget.primaryColor,
                      color2: widget.secondaryColor,
                    ),
                  ),
                ),
                // Core orb
                Transform.scale(
                  scale: _breathAnim.value,
                  child: Container(
                    width: widget.size,
                    height: widget.size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          widget.secondaryColor.withValues(alpha: 0.9),
                          widget.primaryColor.withValues(alpha: 0.7),
                          widget.primaryColor.withValues(alpha: 0.3),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.4, 0.7, 1.0],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: widget.primaryColor
                              .withValues(alpha: 0.5 * _pulseAnim.value),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                        BoxShadow(
                          color: widget.secondaryColor
                              .withValues(alpha: 0.3 * _pulseAnim.value),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        Icons.auto_awesome,
                        color: Colors.white.withValues(alpha: 0.9),
                        size: widget.size * 0.35,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        if (widget.label != null) ...[
          const SizedBox(height: 16),
          Text(
            widget.label!,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}

class _OrbRingPainter extends CustomPainter {
  final Color color1;
  final Color color2;

  _OrbRingPainter({required this.color1, required this.color2});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..shader = SweepGradient(
        colors: [
          color1.withValues(alpha: 0),
          color1.withValues(alpha: 0.8),
          color2.withValues(alpha: 0.8),
          color2.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Scanning Beam Widget ─────────────────────────────────────────────────────
class ScanningBeam extends StatefulWidget {
  final double width;
  final double height;
  final bool isActive;

  const ScanningBeam({
    super.key,
    required this.width,
    required this.height,
    this.isActive = true,
  });

  @override
  State<ScanningBeam> createState() => _ScanningBeamState();
}

class _ScanningBeamState extends State<ScanningBeam>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _anim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    if (widget.isActive) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(ScanningBeam oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isActive) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.width, widget.height),
          painter: _ScanPainter(progress: _anim.value),
        );
      },
    );
  }
}

class _ScanPainter extends CustomPainter {
  final double progress;

  _ScanPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final y = progress * size.height;

    final beamPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.cyan.withValues(alpha: 0),
          AppColors.cyan.withValues(alpha: 0.9),
          AppColors.cyan.withValues(alpha: 0),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(0, y - 20, size.width, 40));

    canvas.drawRect(Rect.fromLTWH(0, y - 20, size.width, 40), beamPaint);

    // Core scan line
    final linePaint = Paint()
      ..color = AppColors.cyan
      ..strokeWidth = 1.5
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
  }

  @override
  bool shouldRepaint(_ScanPainter old) => old.progress != progress;
}
