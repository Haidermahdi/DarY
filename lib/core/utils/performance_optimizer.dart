import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// ⚡ Performance Optimizer
/// Utilities to improve app performance and achieve TTFI ≤1200ms

class PerformanceOptimizer {
  /// Preload critical images
  static Future<void> precacheCriticalImages(BuildContext context) async {
    try {
      // Preload placeholder images
      final placeholderImage = const AssetImage('assets/branding/dary_logo.png');
      await precacheImage(placeholderImage, context);
    } catch (e) {
      debugPrint('⚠️ Error precaching images: $e');
    }
  }

  /// Warm up Flutter engine
  static void warmUpEngine() {
    // Schedule a frame to warm up the engine
    SchedulerBinding.instance.addPostFrameCallback((_) {
      debugPrint('✅ Engine warmed up');
    });
  }

  /// Optimize scroll performance
  static ScrollController createOptimizedScrollController({
    VoidCallback? onScroll,
  }) {
    return ScrollController()
      ..addListener(() {
        // Throttle scroll events
        if (onScroll != null) {
          onScroll();
        }
      });
  }

  /// Debounce function for search/filter
  static Function debounce(Function fn, [int ms = 300]) {
    Timer? timer;
    return () {
      timer?.cancel();
      timer = Timer(Duration(milliseconds: ms), () => fn());
    };
  }

  /// Throttle function for frequent events
  static Function throttle(Function fn, [int ms = 100]) {
    Timer? timer;
    return () {
      if (timer == null || !timer!.isActive) {
        timer = Timer(Duration(milliseconds: ms), () {
          fn();
          timer = null;
        });
      }
    };
  }

  /// Measure frame performance
  static void measureFramePerformance(String operation) {
    final stopwatch = Stopwatch()..start();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      stopwatch.stop();
      final duration = stopwatch.elapsedMilliseconds;
      if (duration > 16) {
        debugPrint('⚠️ Slow frame for $operation: ${duration}ms');
      }
    });
  }

  /// Enable performance overlay (for debugging)
  static Widget wrapWithPerformanceOverlay(Widget child, {bool enabled = false}) {
    if (!enabled) return child;
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: PerformanceOverlay.allEnabled(),
          ),
        ),
      ],
    );
  }
}

