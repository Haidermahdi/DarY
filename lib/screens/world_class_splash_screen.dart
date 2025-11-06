import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../app/advanced_theme.dart';

/// 🎬 World-Class Splash Screen
/// Animated DarY logo with gradient background

class WorldClassSplashScreen extends StatefulWidget {
  const WorldClassSplashScreen({super.key});

  @override
  State<WorldClassSplashScreen> createState() => _WorldClassSplashScreenState();
}

class _WorldClassSplashScreenState extends State<WorldClassSplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _gradientController;
  late AnimationController _logoController;
  late Animation<double> _logoOpacity;
  late Animation<double> _logoScale;
  late Animation<double> _textOpacity;

  @override
  void initState() {
    super.initState();
    
    // Subtle gradient animation (lighter for performance)
    _gradientController = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    )..repeat();
    
    // Faster logo animation for quicker launch
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );
    
    _logoScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
      ),
    );
    
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.5, 1.0, curve: Curves.easeIn),
      ),
    );
    
    _logoController.forward();
    
    // Faster navigation - reduced to 1.5 seconds for quicker app launch
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        context.go('/auth/login');
      }
    });
  }

  @override
  void dispose() {
    _gradientController.dispose();
    _logoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: AnimatedBuilder(
        animation: _gradientController,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        DarYAdvancedColors.backgroundDark,
                        DarYAdvancedColors.primaryDark,
                      ]
                    : [
                        DarYAdvancedColors.primary,
                        DarYAdvancedColors.primaryLight,
                      ],
                transform: GradientRotation(
                  _gradientController.value * 2 * math.pi,
                ),
              ),
            ),
            child: SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Animated Logo
                    AnimatedBuilder(
                      animation: _logoController,
                      builder: (context, child) {
                        return Opacity(
                          opacity: _logoOpacity.value,
                          child: Transform.scale(
                            scale: _logoScale.value,
                            child: _buildAnimatedLogo(),
                          ),
                        );
                      },
                    ),
                    
                    const SizedBox(height: DarYSpacing.xl),
                    
                    // Welcome Text - Only "داري"
                    AnimatedBuilder(
                      animation: _logoController,
                      builder: (context, child) {
                        return Opacity(
                          opacity: _textOpacity.value,
                          child: Text(
                            'داري',
                            style: GoogleFonts.tajawal(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 64,
                              letterSpacing: 2,
                              height: 1.2,
                              shadows: [
                                Shadow(
                                  offset: const Offset(0, 4),
                                  blurRadius: 12,
                                  color: Colors.black.withOpacity(0.3),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    
                    const SizedBox(height: DarYSpacing.xxl),
                    
                    // Loading Indicator
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.white.withOpacity(0.8),
                        ),
                        strokeWidth: 3,
                      ),
                    ).animate(
                      onComplete: (controller) => controller.repeat(),
                    ).fadeIn(delay: 1000.ms),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAnimatedLogo() {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 1000),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return CustomPaint(
          size: const Size(120, 120),
          painter: DarYLogoPainter(progress: value),
        );
      },
    );
  }
}

/// Custom Logo Painter
/// Draws an animated house icon (square + triangle roof)
class DarYLogoPainter extends CustomPainter {
  final double progress;

  DarYLogoPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final center = Offset(size.width / 2, size.height / 2);
    final houseSize = size.width * 0.6;
    
    // House base (square)
    final baseLeft = center.dx - houseSize / 2;
    final baseTop = center.dy - houseSize / 6;
    final baseRight = center.dx + houseSize / 2;
    final baseBottom = center.dy + houseSize / 2;
    
    // Roof (triangle)
    final roofTop = center.dy - houseSize / 2;
    
    // Calculate drawing progress
    final basePath = Path();
    final roofPath = Path();
    
    if (progress > 0) {
      // Draw base (square) - first 60% of animation
      final baseProgress = (progress * 1.67).clamp(0.0, 1.0);
      
      // Bottom line
      if (baseProgress > 0) {
        final bottomProgress = (baseProgress * 4).clamp(0.0, 1.0);
        basePath.moveTo(baseLeft, baseBottom);
        basePath.lineTo(
          baseLeft + (baseRight - baseLeft) * bottomProgress,
          baseBottom,
        );
      }
      
      // Right line
      if (baseProgress > 0.25) {
        final rightProgress = ((baseProgress - 0.25) * 4).clamp(0.0, 1.0);
        basePath.moveTo(baseRight, baseBottom);
        basePath.lineTo(
          baseRight,
          baseBottom - (baseBottom - baseTop) * rightProgress,
        );
      }
      
      // Top line
      if (baseProgress > 0.5) {
        final topProgress = ((baseProgress - 0.5) * 4).clamp(0.0, 1.0);
        basePath.moveTo(baseRight, baseTop);
        basePath.lineTo(
          baseRight - (baseRight - baseLeft) * topProgress,
          baseTop,
        );
      }
      
      // Left line
      if (baseProgress > 0.75) {
        final leftProgress = ((baseProgress - 0.75) * 4).clamp(0.0, 1.0);
        basePath.moveTo(baseLeft, baseTop);
        basePath.lineTo(
          baseLeft,
          baseTop + (baseBottom - baseTop) * leftProgress,
        );
      }
    }
    
    // Draw roof (triangle) - last 40% of animation
    if (progress > 0.6) {
      final roofProgress = ((progress - 0.6) / 0.4).clamp(0.0, 1.0);
      
      // Left roof line
      if (roofProgress > 0) {
        final leftRoofProgress = (roofProgress * 2).clamp(0.0, 1.0);
        roofPath.moveTo(baseLeft, baseTop);
        roofPath.lineTo(
          baseLeft + (center.dx - baseLeft) * leftRoofProgress,
          baseTop - (baseTop - roofTop) * leftRoofProgress,
        );
      }
      
      // Right roof line
      if (roofProgress > 0.5) {
        final rightRoofProgress = ((roofProgress - 0.5) * 2).clamp(0.0, 1.0);
        roofPath.moveTo(center.dx, roofTop);
        roofPath.lineTo(
          center.dx + (baseRight - center.dx) * rightRoofProgress,
          roofTop + (baseTop - roofTop) * rightRoofProgress,
        );
      }
    }
    
    canvas.drawPath(basePath, paint);
    canvas.drawPath(roofPath, paint);
    
    // Draw door (simple rectangle) - appears at the end
    if (progress > 0.85) {
      final doorProgress = ((progress - 0.85) / 0.15).clamp(0.0, 1.0);
      final doorWidth = houseSize * 0.25;
      final doorHeight = houseSize * 0.35;
      final doorLeft = center.dx - doorWidth / 2;
      final doorTop = baseBottom - doorHeight;
      
      final doorPath = Path();
      doorPath.addRect(Rect.fromLTWH(
        doorLeft,
        doorTop + doorHeight * (1 - doorProgress),
        doorWidth,
        doorHeight * doorProgress,
      ));
      
      canvas.drawPath(doorPath, paint);
    }
  }

  @override
  bool shouldRepaint(DarYLogoPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

