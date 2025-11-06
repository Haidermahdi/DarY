import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../app/advanced_theme.dart';

/// 🎨 Dynamic Animated Background for Home
/// Luxurious moving gradient + geometric shapes
/// No images - pure Flutter vector graphics

class AnimatedHomeBackground extends StatefulWidget {
  const AnimatedHomeBackground({super.key});

  @override
  State<AnimatedHomeBackground> createState() => _AnimatedHomeBackgroundState();
}

class _AnimatedHomeBackgroundState extends State<AnimatedHomeBackground>
    with TickerProviderStateMixin {
  late AnimationController _gradientController;
  late AnimationController _shape1Controller;
  late AnimationController _shape2Controller;
  late AnimationController _shape3Controller;

  @override
  void initState() {
    super.initState();

    // Slower gradient animation for better performance
    _gradientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15), // Slower = less CPU
    )..repeat(reverse: true);

    // Shape animations (slower for better performance)
    _shape1Controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30), // Slower
    )..repeat(reverse: true);

    _shape2Controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 25), // Slower
    )..repeat(reverse: true);

    _shape3Controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 35), // Slower
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _gradientController.dispose();
    _shape1Controller.dispose();
    _shape2Controller.dispose();
    _shape3Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return SizedBox.expand(
      child: Stack(
        children: [
          // Base animated gradient
          AnimatedBuilder(
            animation: _gradientController,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? [
                            const Color(0xFF0A0E0A),
                            const Color(0xFF1A1F1A),
                            const Color(0xFF0F140F),
                          ]
                        : [
                            DarYAdvancedColors.background,
                            DarYAdvancedColors.primaryLight.withOpacity(0.1),
                            DarYAdvancedColors.background,
                          ],
                    stops: [
                      0.0,
                      0.3 + (_gradientController.value * 0.4),
                      1.0,
                    ],
                  ),
                ),
              );
            },
          ),

          // Animated geometric shapes
          ..._buildAnimatedShapes(isDark),

          // Subtle overlay for depth
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [
                        Colors.black.withOpacity(0.3),
                        Colors.transparent,
                        Colors.black.withOpacity(0.5),
                      ]
                    : [
                        Colors.white.withOpacity(0.3),
                        Colors.transparent,
                        Colors.white.withOpacity(0.2),
                      ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildAnimatedShapes(bool isDark) {
    return [
      // Shape 1 - Top right circle
      AnimatedBuilder(
        animation: _shape1Controller,
        builder: (context, child) {
          return Positioned(
            top: -100 + (_shape1Controller.value * 50),
            right: -150 + (_shape1Controller.value * 30),
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: isDark
                      ? [
                          DarYAdvancedColors.primary.withOpacity(0.15),
                          Colors.transparent,
                        ]
                      : [
                          DarYAdvancedColors.primary.withOpacity(0.08),
                          Colors.transparent,
                        ],
                ),
              ),
            ),
          );
        },
      ),

      // Shape 2 - Middle left wave
      AnimatedBuilder(
        animation: _shape2Controller,
        builder: (context, child) {
          return Positioned(
            top: 200 + (_shape2Controller.value * 80),
            left: -200 + (_shape2Controller.value * 40),
            child: CustomPaint(
              size: const Size(500, 300),
              painter: _WavePainter(
                color: isDark
                    ? DarYAdvancedColors.accent.withOpacity(0.1)
                    : DarYAdvancedColors.accent.withOpacity(0.05),
                animation: _shape2Controller.value,
              ),
            ),
          );
        },
      ),

      // Shape 3 - Bottom right blob
      AnimatedBuilder(
        animation: _shape3Controller,
        builder: (context, child) {
          return Positioned(
            bottom: -150 + (_shape3Controller.value * 60),
            right: -100 + (_shape3Controller.value * 40),
            child: Transform.rotate(
              angle: _shape3Controller.value * math.pi * 2,
              child: Container(
                width: 350,
                height: 350,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  gradient: LinearGradient(
                    colors: isDark
                        ? [
                            DarYAdvancedColors.primary.withOpacity(0.12),
                            DarYAdvancedColors.accent.withOpacity(0.08),
                            Colors.transparent,
                          ]
                        : [
                            DarYAdvancedColors.primary.withOpacity(0.06),
                            DarYAdvancedColors.accent.withOpacity(0.04),
                            Colors.transparent,
                          ],
                  ),
                ),
              ),
            ),
          );
        },
      ),

      // Shape 4 - Floating accent circle
      AnimatedBuilder(
        animation: _shape1Controller,
        builder: (context, child) {
          return Positioned(
            top: 400 - (_shape1Controller.value * 30),
            left: 50 + (_shape1Controller.value * 20),
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: isDark
                      ? [
                          DarYAdvancedColors.accent.withOpacity(0.15),
                          Colors.transparent,
                        ]
                      : [
                          DarYAdvancedColors.accent.withOpacity(0.08),
                          Colors.transparent,
                        ],
                ),
              ),
            ),
          );
        },
      ),
    ];
  }
}

/// Custom Painter for Wave Shape
class _WavePainter extends CustomPainter {
  final Color color;
  final double animation;

  _WavePainter({required this.color, required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    
    // Create smooth wave
    path.moveTo(0, size.height * 0.5);
    
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * (0.3 + animation * 0.2),
      size.width * 0.5,
      size.height * 0.5,
    );
    
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * (0.7 - animation * 0.2),
      size.width,
      size.height * 0.5,
    );
    
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) {
    return oldDelegate.animation != animation;
  }
}

