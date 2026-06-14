import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/auth_provider.dart';
import '../auth/login/login_screen.dart';
import '../auth/login/widgets/ai_character_widget.dart';
import '../dashboard/dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _timelineController;
  late AnimationController _orbitController;
  late AnimationController _pulseController;

  final List<_TechNode> _innerNodes = [];
  final List<_TechNode> _middleNodes = [];
  final List<_TechNode> _outerNodes = [];
  final List<_NeuralConnection> _connections = [];

  @override
  void initState() {
    super.initState();
    _initNodes();

    _timelineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 12000),
    );

    // OPTIMIZATION: Rotation increased to 20s for smoother, slower orbit
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20), 
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startSequence();
    });
  }

  void _initNodes() {
    // Exactly 12 nodes total
    _innerNodes.addAll([
      _TechNode('Flutter', 0, 130, AppColors.cyan, FontAwesomeIcons.flutter),
      _TechNode('Node.js', 2 * math.pi / 5, 130, Colors.greenAccent, FontAwesomeIcons.nodeJs),
      _TechNode('React', 4 * math.pi / 5, 130, Colors.lightBlueAccent, FontAwesomeIcons.react),
      _TechNode('Python', 6 * math.pi / 5, 130, Colors.yellowAccent, FontAwesomeIcons.python),
      _TechNode('MongoDB', 8 * math.pi / 5, 130, Colors.green, FontAwesomeIcons.envira),
    ]);

    _middleNodes.addAll([
      _TechNode('Docker', 0 + (math.pi / 4), 190, Colors.blueAccent, FontAwesomeIcons.docker),
      _TechNode('AWS', 2 * math.pi / 4 + (math.pi / 4), 190, Colors.orangeAccent, FontAwesomeIcons.aws),
      _TechNode('Redis', 4 * math.pi / 4 + (math.pi / 4), 190, Colors.redAccent, FontAwesomeIcons.database),
      _TechNode('PostgreSQL', 6 * math.pi / 4 + (math.pi / 4), 190, Colors.blueGrey, FontAwesomeIcons.server),
    ]);

    _outerNodes.addAll([
      _TechNode('System Design', 0, 260, AppColors.purple, FontAwesomeIcons.diagramProject),
      _TechNode('Communication', 2 * math.pi / 3, 260, Colors.pinkAccent, FontAwesomeIcons.comments),
      _TechNode('Behavioral', 4 * math.pi / 3, 260, Colors.deepPurpleAccent, FontAwesomeIcons.users),
    ]);

    // OPTIMIZATION: Strictly limited to 4 connections to reduce overdraw
    _connections.addAll([
      _NeuralConnection(_innerNodes[0], _outerNodes[0]), // Flutter <-> System Design
      _NeuralConnection(_innerNodes[1], _middleNodes[0]), // Node.js <-> Docker
      _NeuralConnection(_innerNodes[2], _outerNodes[1]), // React <-> Communication
      _NeuralConnection(_middleNodes[1], _outerNodes[0]), // AWS <-> System Design
    ]);
  }

  void _startSequence() {
    _timelineController.forward().then((_) {
      if (mounted) _navigateToNext();
    });

    Future.delayed(const Duration(milliseconds: 7500), () {
      if (mounted) {
        _pulseController.repeat(reverse: true);
      }
    });
  }

  void _navigateToNext() {
    final authProvider = context.read<AuthProvider>();
    final nextScreen = authProvider.isLoggedIn ? const DashboardScreen() : const LoginScreen();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        // OPTIMIZATION: Reduced transition from 1200ms to snappy 800ms
        transitionDuration: const Duration(milliseconds: 800),
        pageBuilder: (context, animation, secondaryAnimation) => nextScreen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _timelineController.dispose();
    _orbitController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  double _getPhaseProgress(double startSec, double endSec) {
    final progress = _timelineController.value * 12.0;
    if (progress <= startSec) return 0.0;
    if (progress >= endSec) return 1.0;
    return (progress - startSec) / (endSec - startSec);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: Listenable.merge([_timelineController, _orbitController, _pulseController]),
        builder: (context, child) {
          final gridOpacity = Curves.easeOut.transform(_getPhaseProgress(0.0, 1.0));
          final nodesOpacity = Curves.easeOut.transform(_getPhaseProgress(1.0, 2.5));
          final connectionsOpacity = Curves.easeInOut.transform(_getPhaseProgress(4.0, 6.0));
          final flowIntensity = Curves.easeInQuint.transform(_getPhaseProgress(5.5, 7.5));
          
          final nodesFadeOut = Curves.easeIn.transform(_getPhaseProgress(8.0, 9.0));
          final finalNodesOpacity = nodesOpacity * (1.0 - nodesFadeOut);

          final logoProgress = Curves.easeOutCubic.transform(_getPhaseProgress(9.0, 10.5));
          final taglineProgress = Curves.easeOut.transform(_getPhaseProgress(10.0, 11.0));
          final coreActivation = Curves.easeInOut.transform(_getPhaseProgress(7.0, 8.5));

          final center = MediaQuery.of(context).size;
          final screenCenter = Offset(center.width / 2, center.height / 2);

          return Stack(
            alignment: Alignment.center,
            children: [
              // OPTIMIZATION: Static Grid is now cached completely in a RepaintBoundary
              if (gridOpacity > 0.01)
                Opacity(
                  opacity: gridOpacity,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      size: center,
                      painter: _StaticGridPainter(),
                    ),
                  ),
                ),

              // OPTIMIZATION: Animated flow is drawn separately so background isn't repainted
              if (connectionsOpacity > 0.01 || flowIntensity > 0.01)
                CustomPaint(
                  size: center,
                  painter: _AnimatedFlowPainter(
                    connectionsOpacity: connectionsOpacity * (1.0 - nodesFadeOut),
                    flowIntensity: flowIntensity * (1.0 - nodesFadeOut),
                    orbitAngle: _orbitController.value * math.pi * 2,
                    innerNodes: _innerNodes,
                    middleNodes: _middleNodes,
                    outerNodes: _outerNodes,
                    connections: _connections,
                  ),
                ),

              if (finalNodesOpacity > 0.01)
                ..._buildNodes(screenCenter, finalNodesOpacity),

              if (logoProgress > 0.01)
                Positioned(
                  bottom: center.height * 0.15,
                  child: Column(
                    children: [
                      ClipRect(
                        child: Transform.translate(
                          offset: Offset(0, 30 * (1.0 - logoProgress)),
                          child: Opacity(
                            opacity: logoProgress,
                            child: ShaderMask(
                              shaderCallback: (bounds) =>
                                  AppColors.gradientPurpleCyan.createShader(bounds),
                              child: Text(
                                'InterviewAce',
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: 34,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -1.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Transform.translate(
                        offset: Offset(0, 20 * (1.0 - taglineProgress)),
                        child: Opacity(
                          opacity: taglineProgress,
                          child: Text(
                            'Prepare Smarter. Interview Better.',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 16,
                              color: AppColors.textSecondary,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              Hero(
                tag: 'ai_character',
                child: AiCharacterWidget(
                  state: coreActivation > 0.5 ? CharacterState.celebrating : CharacterState.idle,
                  size: 160 + (20 * coreActivation * _pulseController.value),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildNodes(Offset center, double opacity) {
    final List<Widget> widgets = [];
    final angleBase = _orbitController.value * math.pi * 2;

    void addRings(List<_TechNode> nodes, double speedMultiplier) {
      for (var node in nodes) {
        final currentAngle = node.baseAngle + (angleBase * speedMultiplier);
        final dx = math.cos(currentAngle) * node.radius;
        final dy = math.sin(currentAngle) * node.radius;

        widgets.add(
          Transform.translate(
            offset: Offset(dx, dy),
            child: Opacity(
              opacity: opacity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surface.withValues(alpha: 0.9),
                      border: Border.all(color: node.color.withValues(alpha: 0.5), width: 1.5),
                    ),
                    child: Center(
                      child: FaIcon(
                        node.icon,
                        color: node.color,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    node.name,
                    style: GoogleFonts.spaceGrotesk(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
    }

    addRings(_innerNodes, 1.0);
    addRings(_middleNodes, -0.6);
    addRings(_outerNodes, 0.4);

    return widgets;
  }
}

class _TechNode {
  final String name;
  final double baseAngle;
  final double radius;
  final Color color;
  final dynamic icon;

  _TechNode(this.name, this.baseAngle, this.radius, this.color, this.icon);

  Offset getCurrentPosition(Offset center, double angleBase, double speedMultiplier) {
    final currentAngle = baseAngle + (angleBase * speedMultiplier);
    return Offset(
      center.dx + math.cos(currentAngle) * radius,
      center.dy + math.sin(currentAngle) * radius,
    );
  }
}

class _NeuralConnection {
  final _TechNode nodeA;
  final _TechNode nodeB;
  _NeuralConnection(this.nodeA, this.nodeB);
}

// OPTIMIZATION: Separated static grid to avoid repaints
class _StaticGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final Paint gridPaint = Paint()
      ..color = AppColors.cyan.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(center, 130, gridPaint);
    canvas.drawCircle(center, 190, gridPaint);
    canvas.drawCircle(center, 260, gridPaint);

    for (int i = 0; i < 12; i++) {
      final angle = (i * math.pi * 2) / 12;
      canvas.drawLine(
        Offset(center.dx + math.cos(angle) * 100, center.dy + math.sin(angle) * 100),
        Offset(center.dx + math.cos(angle) * 320, center.dy + math.sin(angle) * 320),
        gridPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StaticGridPainter oldDelegate) => false;
}

// OPTIMIZATION: Focused animated painter for connections and lightweight particles
class _AnimatedFlowPainter extends CustomPainter {
  final double connectionsOpacity;
  final double flowIntensity;
  final double orbitAngle;
  final List<_TechNode> innerNodes;
  final List<_TechNode> middleNodes;
  final List<_TechNode> outerNodes;
  final List<_NeuralConnection> connections;

  _AnimatedFlowPainter({
    required this.connectionsOpacity,
    required this.flowIntensity,
    required this.orbitAngle,
    required this.innerNodes,
    required this.middleNodes,
    required this.outerNodes,
    required this.connections,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    double getSpeed(_TechNode node) {
      if (innerNodes.contains(node)) return 1.0;
      if (middleNodes.contains(node)) return -0.6;
      return 0.4;
    }

    if (connectionsOpacity > 0) {
      for (var conn in connections) {
        final posA = conn.nodeA.getCurrentPosition(center, orbitAngle, getSpeed(conn.nodeA));
        final posB = conn.nodeB.getCurrentPosition(center, orbitAngle, getSpeed(conn.nodeB));

        final gradientPaint = Paint()
          ..shader = LinearGradient(
            colors: [
              conn.nodeA.color.withValues(alpha: 0.5 * connectionsOpacity),
              conn.nodeB.color.withValues(alpha: 0.5 * connectionsOpacity),
            ],
          ).createShader(Rect.fromPoints(posA, posB))
          ..strokeWidth = 2.0
          ..style = PaintingStyle.stroke;

        final controlPoint = Offset(
          (posA.dx + posB.dx) / 2 + 30 * math.sin(orbitAngle),
          (posA.dy + posB.dy) / 2 + 30 * math.cos(orbitAngle),
        );

        final Path path = Path()
          ..moveTo(posA.dx, posA.dy)
          ..quadraticBezierTo(controlPoint.dx, controlPoint.dy, posB.dx, posB.dy);

        canvas.drawPath(path, gradientPaint);
      }
    }

    if (flowIntensity > 0.0) {
      final allNodes = [...innerNodes, ...middleNodes, ...outerNodes];
      final Paint particlePaint = Paint()
        ..color = AppColors.cyan.withValues(alpha: flowIntensity)
        ..style = PaintingStyle.fill;

      // OPTIMIZATION: Reduced from 5 to 4 particles per node = 48 total (Below max 50)
      for (var node in allNodes) {
        final pos = node.getCurrentPosition(center, orbitAngle, getSpeed(node));
        final dist = (pos - center).distance;
        
        for (int i = 0; i < 4; i++) {
          final particleProgress = (orbitAngle * 2.0 + (i * 0.25)) % 1.0;
          final wobble = math.sin(particleProgress * math.pi) * 20.0 * (i % 2 == 0 ? 1 : -1);
          final angleToCenter = math.atan2(center.dy - pos.dy, center.dx - pos.dx);
          
          final currentRadius = dist * (1.0 - particleProgress);
          
          final px = center.dx - math.cos(angleToCenter) * currentRadius + math.cos(angleToCenter + math.pi/2) * wobble;
          final py = center.dy - math.sin(angleToCenter) * currentRadius + math.sin(angleToCenter + math.pi/2) * wobble;

          particlePaint.color = node.color.withValues(alpha: flowIntensity * (1.0 - particleProgress));
          canvas.drawCircle(Offset(px, py), 2.5, particlePaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AnimatedFlowPainter oldDelegate) {
    return orbitAngle != oldDelegate.orbitAngle ||
           connectionsOpacity != oldDelegate.connectionsOpacity ||
           flowIntensity != oldDelegate.flowIntensity;
  }
}
