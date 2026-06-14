import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/glassmorphism_card.dart';

class KnowledgeUniverse extends StatefulWidget {
  const KnowledgeUniverse({super.key});

  @override
  State<KnowledgeUniverse> createState() => _KnowledgeUniverseState();
}

class _KnowledgeUniverseState extends State<KnowledgeUniverse> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassmorphismCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Knowledge Universe',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 300,
            width: double.infinity,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return RepaintBoundary(
                  child: CustomPaint(
                    painter: _UniversePainter(rotation: _controller.value * math.pi * 2),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _UniverseNode {
  final String label;
  final dynamic icon;
  final double radius;
  final double angleOffset;
  final Color color;

  _UniverseNode(this.label, this.icon, this.radius, this.angleOffset, this.color);
}

class _UniversePainter extends CustomPainter {
  final double rotation;

  _UniversePainter({required this.rotation});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
    // Static connections background
    final bgPaint = Paint()
      ..color = AppColors.glassBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
      
    canvas.drawCircle(center, 60, bgPaint);
    canvas.drawCircle(center, 120, bgPaint);

    final List<_UniverseNode> nodes = [
      _UniverseNode('Flutter', FontAwesomeIcons.flutter, 60, 0, AppColors.cyan),
      _UniverseNode('Node.js', FontAwesomeIcons.nodeJs, 60, math.pi * 0.66, Colors.greenAccent),
      _UniverseNode('React', FontAwesomeIcons.react, 60, math.pi * 1.33, Colors.blueAccent),
      
      _UniverseNode('System Design', FontAwesomeIcons.diagramProject, 120, math.pi * 0.3, AppColors.purple),
      _UniverseNode('AWS', FontAwesomeIcons.aws, 120, math.pi * 0.9, Colors.orangeAccent),
      _UniverseNode('Behavioral', FontAwesomeIcons.users, 120, math.pi * 1.5, Colors.pinkAccent),
      _UniverseNode('REST API', FontAwesomeIcons.server, 120, math.pi * 1.8, Colors.blueGrey),
    ];

    for (var node in nodes) {
      final currentAngle = node.angleOffset + (node.radius == 60 ? rotation : -rotation * 0.5);
      final x = center.dx + math.cos(currentAngle) * node.radius;
      final y = center.dy + math.sin(currentAngle) * node.radius;

      // Draw connection to center
      final linkPaint = Paint()
        ..color = node.color.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawLine(center, Offset(x, y), linkPaint);

      // Draw node background
      final nodePaint = Paint()
        ..color = AppColors.surface
        ..style = PaintingStyle.fill;
      final borderPaint = Paint()
        ..color = node.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
        
      canvas.drawCircle(Offset(x, y), 16, nodePaint);
      canvas.drawCircle(Offset(x, y), 16, borderPaint);

      // Label
      final textPainter = TextPainter(
        text: TextSpan(
          text: node.label,
          style: GoogleFonts.spaceGrotesk(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, y + 20),
      );
    }
    
    // Center AI Core
    final corePaint = Paint()
      ..color = AppColors.cyan
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 12, corePaint);
    final coreGlow = Paint()
      ..color = AppColors.purple.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, 16, coreGlow);
  }

  @override
  bool shouldRepaint(covariant _UniversePainter oldDelegate) {
    return rotation != oldDelegate.rotation;
  }
}
