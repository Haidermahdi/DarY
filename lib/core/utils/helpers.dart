import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// 🛠️ Helper Utilities
/// Common helper functions

class Helpers {
  // Format price with Arabic locale
  static String formatPrice(double price, {String currency = 'د.ع'}) {
    final formatter = NumberFormat('#,###', 'ar');
    return '${formatter.format(price)} $currency';
  }
  
  // Format area
  static String formatArea(double area) {
    final formatter = NumberFormat('#,###.#', 'ar');
    return '${formatter.format(area)} م²';
  }
  
  // Format date (relative or absolute)
  static String formatDate(DateTime date, {bool relative = true}) {
    if (relative) {
      final now = DateTime.now();
      final diff = now.difference(date);
      
      if (diff.inDays == 0) {
        if (diff.inHours == 0) {
          if (diff.inMinutes == 0) {
            return 'الآن';
          }
          return 'منذ ${diff.inMinutes} دقيقة';
        }
        return 'منذ ${diff.inHours} ساعة';
      } else if (diff.inDays == 1) {
        return 'أمس';
      } else if (diff.inDays < 7) {
        return 'منذ ${diff.inDays} أيام';
      } else if (diff.inDays < 30) {
        final weeks = (diff.inDays / 7).floor();
        return 'منذ $weeks ${weeks == 1 ? 'أسبوع' : 'أسابيع'}';
      } else if (diff.inDays < 365) {
        final months = (diff.inDays / 30).floor();
        return 'منذ $months ${months == 1 ? 'شهر' : 'أشهر'}';
      }
    }
    
    return DateFormat('dd/MM/yyyy', 'ar').format(date);
  }
  
  // Format phone number
  static String formatPhone(String phone) {
    // Remove all non-numeric characters
    final cleaned = phone.replaceAll(RegExp(r'\D'), '');
    
    // Iraq format: +964 7XX XXX XXXX
    if (cleaned.startsWith('964') && cleaned.length == 12) {
      return '+${cleaned.substring(0, 3)} ${cleaned.substring(3, 6)} ${cleaned.substring(6, 9)} ${cleaned.substring(9)}';
    } else if (cleaned.startsWith('07') && cleaned.length == 11) {
      return '0${cleaned.substring(1, 4)} ${cleaned.substring(4, 7)} ${cleaned.substring(7)}';
    }
    
    return phone;
  }
  
  // Launch phone call
  static Future<bool> makePhoneCall(String phoneNumber) async {
    final uri = Uri.parse('tel:$phoneNumber');
    return await launchUrl(uri);
  }
  
  // Launch WhatsApp
  static Future<bool> openWhatsApp(String phoneNumber, {String? message}) async {
    // Clean phone number
    final cleaned = phoneNumber.replaceAll(RegExp(r'\D'), '');
    
    // Ensure it starts with country code
    final withCountryCode = cleaned.startsWith('964') ? cleaned : '964${cleaned.substring(1)}';
    
    // Build WhatsApp URL
    final url = message != null
        ? 'https://wa.me/$withCountryCode?text=${Uri.encodeComponent(message)}'
        : 'https://wa.me/$withCountryCode';
    
    final uri = Uri.parse(url);
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
  
  // Launch Google Maps directions
  static Future<bool> openDirections(double lat, double lng, {String? label}) async {
    final url = 'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng${label != null ? '&destination_place_id=$label' : ''}';
    final uri = Uri.parse(url);
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
  
  // Copy to clipboard
  static void copyToClipboard(BuildContext context, String text, {String? message}) {
    // Using deprecated method for compatibility
    // ignore: deprecated_member_use
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message ?? 'تم النسخ'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
  
  // Show error dialog
  static Future<void> showErrorDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }
  
  // Show confirmation dialog
  static Future<bool> showConfirmDialog(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'نعم',
    String cancelText = 'لا',
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelText),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmText),
          ),
        ],
      ),
    );
    
    return result ?? false;
  }
  
  // Calculate distance between two coordinates (Haversine formula)
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadius = 6371; // km
    
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    
    final a = (sin(dLat / 2) * sin(dLat / 2)) +
        (cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2));
    
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadius * c;
  }
  
  static double _toRadians(double degrees) {
    return degrees * (pi / 180);
  }
  
  // Get greeting based on time of day
  static String getGreeting() {
    final hour = DateTime.now().hour;
    
    if (hour < 12) {
      return 'صباح الخير';
    } else if (hour < 17) {
      return 'مساء الخير';
    } else {
      return 'مساء الخير';
    }
  }
}

// Import dart:math for sin, cos, sqrt, etc.
import 'dart:math';

