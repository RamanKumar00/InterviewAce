import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

enum CharacterState {
  idle,
  lookingAtEmail,
  coveringEyes,
  waitingForOTP,
  error,
  celebrating,
  waving,
  confused,
  thinking,
  happy,
  thumbsUp,
  scanning,
}

class AiCharacterWidget extends StatefulWidget {
  final CharacterState state;
  final double size;

  const AiCharacterWidget({
    super.key,
    this.state = CharacterState.idle,
    this.size = 160,
  });

  @override
  State<AiCharacterWidget> createState() => _AiCharacterWidgetState();
}

class _AiCharacterWidgetState extends State<AiCharacterWidget>
    with TickerProviderStateMixin {
  
  late AnimationController _rotationController;
  late AnimationController _breathController;
  late AnimationController _pulseController;
  late AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void didUpdateWidget(covariant AiCharacterWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _handleStateChange();
    }
  }

  void _handleStateChange() {
    switch (widget.state) {
      case CharacterState.error:
      case CharacterState.confused:
        _shakeController.forward(from: 0);
        _rotationController.duration = const Duration(seconds: 2);
        _rotationController.repeat();
        break;
      case CharacterState.celebrating:
      case CharacterState.happy:
      case CharacterState.thumbsUp:
      case CharacterState.waving:
        _pulseController.repeat(reverse: true);
        _rotationController.duration = const Duration(seconds: 4);
        _rotationController.repeat();
        break;
      case CharacterState.waitingForOTP:
      case CharacterState.thinking:
      case CharacterState.scanning:
        _pulseController.stop();
        _breathController.duration = const Duration(milliseconds: 800);
        _breathController.repeat(reverse: true);
        _rotationController.duration = const Duration(seconds: 4);
        _rotationController.repeat();
        break;
      case CharacterState.coveringEyes:
        // Orb compresses to a "secure slit" look via breath scale
        _pulseController.stop();
        _breathController.stop();
        _rotationController.stop();
        break;
      default:
        _pulseController.stop();
        _breathController.duration = const Duration(milliseconds: 2500);
        _breathController.repeat(reverse: true);
        _rotationController.duration = const Duration(seconds: 10);
        _rotationController.repeat();
        break;
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _breathController.dispose();
    _pulseController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _rotationController, _breathController, 
        _pulseController, _shakeController
      ]),
      builder: (context, child) {
        
        final isError = widget.state == CharacterState.error || widget.state == CharacterState.confused;
        final isSecure = widget.state == CharacterState.coveringEyes;

        double breathScaleY = 1.0 + (Curves.easeInOut.transform(_breathController.value) * 0.05);
        double breathScaleX = 1.0 + (Curves.easeInOut.transform(_breathController.value) * 0.05);
        
        if (isSecure) {
          // Flat horizontal slit
          breathScaleY = 0.3;
          breathScaleX = 1.2;
        }

        final pulseScale = 1.0 + (_pulseController.value * 0.15);
        
        double shakeX = 0;
        if (_shakeController.isAnimating) {
          shakeX = math.sin(_shakeController.value * math.pi * 5) * 12; 
        }

        return Transform.translate(
          offset: Offset(shakeX, 0),
          child: Transform.scale(
            scaleX: breathScaleX * pulseScale,
            scaleY: breathScaleY * pulseScale,
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: CustomPaint(
                painter: _OrbPainter(
                  rotation: _rotationController.value * math.pi * 2,
                  isError: isError,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OrbPainter extends CustomPainter {
  final double rotation;
  final bool isError;

  _OrbPainter({
    required this.rotation,
    required this.isError,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2.5;

    final primaryColor = isError ? Colors.redAccent : AppColors.cyan;
    final secondaryColor = isError ? Colors.deepOrange : AppColors.purple;
    final coreColor = isError ? Colors.orangeAccent : Colors.white;

    // 1. Core Glow (Radial Gradient)
    final coreGlowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          coreColor.withValues(alpha: 0.9),
          primaryColor.withValues(alpha: 0.6),
          secondaryColor.withValues(alpha: 0.2),
          Colors.transparent,
        ],
        stops: const [0.1, 0.4, 0.7, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.5))
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(center, radius * 1.2, coreGlowPaint);

    // 2. Solid Core
    final corePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primaryColor, secondaryColor],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.fill;
      
    canvas.drawCircle(center, radius * 0.7, corePaint);

    // 3. Rotating Energy Rings (OPTIMIZATION: No MaskFilter.blur used, drastically improves Web FPS)
    void drawEnergyRing(double r, double angle, Color color, double strokeWidth) {
      final rect = Rect.fromCenter(center: center, width: r * 2, height: r * 2);
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, angle, math.pi * 1.2, false, paint);
      canvas.drawArc(rect, angle + math.pi * 1.4, math.pi * 0.4, false, paint);
    }

    // Outer Ring (Rotates clockwise)
    drawEnergyRing(radius * 1.1, rotation, primaryColor.withValues(alpha: 0.8), 4);
    
    // Inner Ring (Rotates counter-clockwise faster)
    drawEnergyRing(radius * 0.9, -rotation * 1.5, secondaryColor.withValues(alpha: 0.8), 6);
  }

  @override
  bool shouldRepaint(covariant _OrbPainter oldDelegate) {
    return rotation != oldDelegate.rotation || isError != oldDelegate.isError;
  }
}
