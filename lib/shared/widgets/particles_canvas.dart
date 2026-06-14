import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

// ─── Particle Model ───────────────────────────────────────────────────────────
class NeuralParticle {
  Offset position;
  Offset velocity;
  double radius;
  double opacity;
  Color color;
  double life;
  double maxLife;

  NeuralParticle({
    required this.position,
    required this.velocity,
    required this.radius,
    required this.opacity,
    required this.color,
    required this.life,
    required this.maxLife,
  });
}

// ─── Neural Network Painter ───────────────────────────────────────────────────
class NeuralNetworkPainter extends CustomPainter {
  final List<NeuralParticle> particles;
  final double animValue;
  final Offset mouseOffset;
  final double connectionDistance;

  NeuralNetworkPainter({
    required this.particles,
    required this.animValue,
    this.mouseOffset = Offset.zero,
    this.connectionDistance = 120,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()..style = PaintingStyle.stroke;
    final dotPaint = Paint()..style = PaintingStyle.fill;

    // Draw connections
    for (int i = 0; i < particles.length; i++) {
      for (int j = i + 1; j < particles.length; j++) {
        final dist = (particles[i].position - particles[j].position).distance;
        if (dist < connectionDistance) {
          final opacity = (1 - dist / connectionDistance) * 0.3;
          linePaint.color = AppColors.cyan.withValues(alpha: opacity);
          linePaint.strokeWidth = 0.5;
          canvas.drawLine(particles[i].position, particles[j].position, linePaint);
        }
      }
    }

    // Draw particles
    for (final p in particles) {
      final lifeRatio = p.life / p.maxLife;
      dotPaint.color = p.color.withValues(alpha: p.opacity * lifeRatio);

      // Glow effect
      final glowPaint = Paint()
        ..color = p.color.withValues(alpha: 0.15 * lifeRatio)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(p.position, p.radius * 2.5, glowPaint);
      canvas.drawCircle(p.position, p.radius, dotPaint);
    }

    // Draw subtle grid
    _drawGrid(canvas, size);
  }

  void _drawGrid(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.purple.withValues(alpha: 0.04)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    const spacing = 60.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(NeuralNetworkPainter old) => true;
}

// ─── Burst Painter ────────────────────────────────────────────────────────────
class BurstPainter extends CustomPainter {
  final List<BurstParticle> particles;

  BurstPainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final p in particles) {
      paint.color = p.color.withValues(alpha: p.opacity);
      canvas.drawCircle(p.position, p.radius, paint);
    }
  }

  @override
  bool shouldRepaint(BurstPainter old) => true;
}

class BurstParticle {
  Offset position;
  final Offset velocity;
  double radius;
  double opacity;
  final Color color;

  BurstParticle({
    required this.position,
    required this.velocity,
    required this.radius,
    required this.opacity,
    required this.color,
  });
}

// ─── Particle Canvas Widget ───────────────────────────────────────────────────
class ParticlesCanvas extends StatefulWidget {
  final Widget child;
  final bool enableParallax;

  const ParticlesCanvas({
    super.key,
    required this.child,
    this.enableParallax = true,
  });

  @override
  State<ParticlesCanvas> createState() => _ParticlesCanvasState();
}

class _ParticlesCanvasState extends State<ParticlesCanvas>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<NeuralParticle> _particles;
  final _random = math.Random();
  Offset _mousePos = Offset.zero;
  Size _size = Size.zero;

  static const _particleCount = 60;
  static final _colors = [
    AppColors.cyan,
    AppColors.purple,
    AppColors.blue,
    AppColors.purpleLight,
    AppColors.cyanLight,
  ];

  @override
  void initState() {
    super.initState();
    _particles = [];
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
    _controller.addListener(_update);
  }

  void _initParticles(Size size) {
    _size = size;
    _particles = List.generate(_particleCount, (_) => _createParticle(size, randomLife: true));
  }

  NeuralParticle _createParticle(Size size, {bool randomLife = false}) {
    final angle = _random.nextDouble() * math.pi * 2;
    final speed = _random.nextDouble() * 0.4 + 0.1;
    return NeuralParticle(
      position: Offset(
        _random.nextDouble() * size.width,
        _random.nextDouble() * size.height,
      ),
      velocity: Offset(math.cos(angle) * speed, math.sin(angle) * speed),
      radius: _random.nextDouble() * 2 + 1,
      opacity: _random.nextDouble() * 0.6 + 0.2,
      color: _colors[_random.nextInt(_colors.length)],
      life: randomLife ? _random.nextDouble() * 300 + 100 : 300 + _random.nextDouble() * 200,
      maxLife: 300 + _random.nextDouble() * 200,
    );
  }

  void _update() {
    if (_size == Size.zero) return;
    for (int i = 0; i < _particles.length; i++) {
      final p = _particles[i];
      p.life -= 0.5;
      p.position = p.position + p.velocity;

      // Wrap around
      if (p.position.dx < 0) p.position = Offset(_size.width, p.position.dy);
      if (p.position.dx > _size.width) p.position = Offset(0, p.position.dy);
      if (p.position.dy < 0) p.position = Offset(p.position.dx, _size.height);
      if (p.position.dy > _size.height) p.position = Offset(p.position.dx, 0);

      if (p.life <= 0) {
        _particles[i] = _createParticle(_size);
      }
    }
    setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: (e) => setState(() => _mousePos = e.localPosition),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          if (_particles.isEmpty || _size != size) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _initParticles(size);
            });
          }
          return Stack(
            children: [
              CustomPaint(
                size: size,
                painter: NeuralNetworkPainter(
                  particles: _particles,
                  animValue: _controller.value,
                  mouseOffset: _mousePos,
                ),
              ),
              widget.child,
            ],
          );
        },
      ),
    );
  }
}
