import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// Monitor app performance and log metrics
class PerformanceMonitor {
  static final PerformanceMonitor _instance = PerformanceMonitor._internal();
  factory PerformanceMonitor() => _instance;
  PerformanceMonitor._internal();

  DateTime? _appStartTime;
  int _frameCount = 0;
  int _droppedFrames = 0;

  void markAppStart() {
    _appStartTime = DateTime.now();
  }

  void markFirstFrame() {
    if (_appStartTime != null) {
      final duration = DateTime.now().difference(_appStartTime!);
      debugPrint('⏱️ Time to First Frame: ${duration.inMilliseconds}ms');
      if (duration.inMilliseconds > 1200) {
        debugPrint('⚠️ TTFI exceeds 1200ms target');
      }
    }
  }

  void startFrameTracking() {
    if (!kReleaseMode) {
      SchedulerBinding.instance.addTimingsCallback(_onFrameTimings);
    }
  }

  void _onFrameTimings(List<FrameTiming> timings) {
    for (final timing in timings) {
      _frameCount++;
      final buildTime = timing.buildDuration.inMilliseconds;
      final rasterTime = timing.rasterDuration.inMilliseconds;
      final totalTime = timing.totalSpan.inMilliseconds;

      // Frame budget at 60fps is ~16.67ms
      if (totalTime > 16) {
        _droppedFrames++;
        if (_droppedFrames % 10 == 0) {
          debugPrint('⚠️ Dropped frames: $_droppedFrames/$_frameCount');
        }
      }
    }
  }

  Map<String, dynamic> getMetrics() {
    return {
      'totalFrames': _frameCount,
      'droppedFrames': _droppedFrames,
      'dropRate': _frameCount > 0 ? _droppedFrames / _frameCount : 0,
    };
  }
}

