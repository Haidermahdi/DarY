import 'package:flutter/foundation.dart';

/// 🖼️ Image Helper
/// Utilities for image optimization and thumbnail generation

class ImageHelper {
  /// Generate thumbnail URL from full image URL
  /// Supports Unsplash, Cloudinary, and generic URLs
  static String getThumbnailUrl(String originalUrl, {int width = 600}) {
    if (originalUrl.isEmpty) return originalUrl;

    // Unsplash URLs
    if (originalUrl.contains('unsplash.com')) {
      // Extract photo ID and add size parameter
      final uri = Uri.parse(originalUrl);
      if (uri.queryParameters.containsKey('w')) {
        // Already has width parameter, update it
        return originalUrl.replaceAll(RegExp(r'w=\d+'), 'w=$width');
      } else {
        // Add width parameter
        final separator = originalUrl.contains('?') ? '&' : '?';
        return '$originalUrl$separator w=$width&auto=format&fit=crop';
      }
    }

    // Cloudinary URLs
    if (originalUrl.contains('cloudinary.com')) {
      // Add transformation parameters
      final parts = originalUrl.split('/upload/');
      if (parts.length == 2) {
        return '${parts[0]}/upload/w_$width,c_fill,q_auto,f_auto/${parts[1]}';
      }
    }

    // Generic URLs - try to add width parameter if supported
    // For other services, return original URL
    return originalUrl;
  }

  /// Get high-quality image URL (1200px)
  static String getHighQualityUrl(String originalUrl) {
    return getThumbnailUrl(originalUrl, width: 1200);
  }

  /// Get medium-quality image URL (600px)
  static String getMediumQualityUrl(String originalUrl) {
    return getThumbnailUrl(originalUrl, width: 600);
  }

  /// Get low-quality placeholder URL (150px)
  static String getPlaceholderUrl(String originalUrl) {
    return getThumbnailUrl(originalUrl, width: 150);
  }

  /// Check if URL supports dynamic resizing
  static bool supportsResizing(String url) {
    return url.contains('unsplash.com') || 
           url.contains('cloudinary.com') ||
           url.contains('images.unsplash.com');
  }
}
