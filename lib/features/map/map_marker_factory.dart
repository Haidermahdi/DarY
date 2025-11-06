import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../models/listing.dart';
import '../../app/advanced_theme.dart';
import 'package:intl/intl.dart';

/// 🎯 Map Marker Factory
/// Creates custom price markers with caching

class MapMarkerFactory {
  // Marker cache by price range
  static final Map<String, BitmapDescriptor> _markerCache = {};
  static final NumberFormat _formatter = NumberFormat('#,###', 'ar');

  /// Price ranges for caching
  static const List<double> _priceRanges = [
    50000000,    // < 50M
    100000000,   // 50M - 100M
    200000000,   // 100M - 200M
    500000000,   // 200M - 500M
    double.infinity, // > 500M
  ];

  /// Get cached marker or create new one
  static Future<BitmapDescriptor> getMarker(
    Listing listing, {
    bool isSelected = false,
  }) async {
    final cacheKey = _getCacheKey(listing.price, isSelected);
    
    if (_markerCache.containsKey(cacheKey)) {
      return _markerCache[cacheKey]!;
    }

    final marker = await _createMarker(listing.price, isSelected);
    _markerCache[cacheKey] = marker;
    return marker;
  }

  /// Get cache key based on price range
  static String _getCacheKey(double price, bool isSelected) {
    String range = 'low';
    if (price > 500000000) {
      range = 'ultra';
    } else if (price > 200000000) {
      range = 'high';
    } else if (price > 100000000) {
      range = 'medium';
    } else if (price > 50000000) {
      range = 'mid';
    }
    
    return '${range}_${isSelected ? 'selected' : 'normal'}';
  }

  /// Create custom marker bitmap
  static Future<BitmapDescriptor> _createMarker(
    double price,
    bool isSelected,
  ) async {
    final priceText = _formatPrice(price);
    final size = isSelected ? 130.0 : 110.0;
    final fontSize = isSelected ? 14.0 : 12.0;

    final pictureRecorder = ui.PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    
    final markerColor = _getMarkerColor(price);
    final paint = Paint()
      ..color = markerColor
      ..style = PaintingStyle.fill;

    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(isSelected ? 0.4 : 0.25)
      ..maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        isSelected ? 8.0 : 4.0,
      );

    // Draw shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(10, 12, size - 20, 32),
        const Radius.circular(16),
      ),
      shadowPaint,
    );

    // Draw marker balloon
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(10, 10, size - 20, 32),
        const Radius.circular(16),
      ),
      paint,
    );

    // Draw white border
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = isSelected ? 3.0 : 2.0;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(10, 10, size - 20, 32),
        const Radius.circular(16),
      ),
      borderPaint,
    );

    // Draw pointer triangle at bottom
    final path = Path();
    path.moveTo(size / 2 - 6, 42);
    path.lineTo(size / 2, 52);
    path.lineTo(size / 2 + 6, 42);
    path.close();
    canvas.drawPath(path, paint);

    // Draw text
    final textPainter = TextPainter(
      text: TextSpan(
        text: priceText,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size - textPainter.width) / 2,
        21 - (textPainter.height / 2),
      ),
    );

    final picture = pictureRecorder.endRecording();
    final image = await picture.toImage(size.toInt(), 60);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);

    return BitmapDescriptor.fromBytes(bytes!.buffer.asUint8List());
  }

  /// Format price for marker
  static String _formatPrice(double price) {
    if (price >= 1000000000) {
      return '${_formatter.format(price / 1000000000)} مليار';
    } else if (price >= 1000000) {
      return '${_formatter.format(price / 1000000)}م';
    } else if (price >= 1000) {
      return '${_formatter.format(price / 1000)}ألف';
    } else {
      return _formatter.format(price);
    }
  }

  /// Get marker color based on price range
  static Color _getMarkerColor(double price) {
    if (price > 500000000) {
      return const Color(0xFFD4AF37); // Gold for ultra-luxury
    } else if (price > 200000000) {
      return DarYAdvancedColors.error; // Red for high
    } else if (price > 100000000) {
      return DarYAdvancedColors.primary; // Primary green for medium
    } else if (price > 50000000) {
      return const Color(0xFF2196F3); // Blue for mid
    } else {
      return DarYAdvancedColors.accent; // Accent for affordable
    }
  }

  /// Create cluster marker
  static Future<BitmapDescriptor> getClusterMarker(int count) async {
    final cacheKey = 'cluster_$count';
    
    if (_markerCache.containsKey(cacheKey)) {
      return _markerCache[cacheKey]!;
    }

    final marker = await _createClusterMarker(count);
    _markerCache[cacheKey] = marker;
    return marker;
  }

  static Future<BitmapDescriptor> _createClusterMarker(int count) async {
    final size = 70.0;
    final pictureRecorder = ui.PictureRecorder();
    final canvas = Canvas(pictureRecorder);

    // Shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    canvas.drawCircle(
      Offset(size / 2, size / 2 + 2),
      size / 2 - 5,
      shadowPaint,
    );

    // Main circle
    final paint = Paint()
      ..color = DarYAdvancedColors.primary
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(size / 2, size / 2),
      size / 2 - 5,
      paint,
    );

    // White border
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawCircle(
      Offset(size / 2, size / 2),
      size / 2 - 5,
      borderPaint,
    );

    // Text
    final textPainter = TextPainter(
      text: TextSpan(
        text: count.toString(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size - textPainter.width) / 2,
        (size - textPainter.height) / 2,
      ),
    );

    final picture = pictureRecorder.endRecording();
    final image = await picture.toImage(size.toInt(), size.toInt());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);

    return BitmapDescriptor.fromBytes(bytes!.buffer.asUint8List());
  }

  /// Clear marker cache
  static void clearCache() {
    _markerCache.clear();
  }
}

