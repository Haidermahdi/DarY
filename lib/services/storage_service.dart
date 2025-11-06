import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

/// 📦 Firebase Storage Service
/// Handles file uploads to Firebase Storage

class FirebaseStorageService {
  final FirebaseStorage _storage;

  FirebaseStorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  /// Upload user profile image
  Future<String> uploadUserProfileImage({
    required String userId,
    required File imageFile,
  }) async {
    try {
      final ref = _storage.ref().child('users/$userId/profile.jpg');
      await ref.putFile(imageFile);
      final url = await ref.getDownloadURL();
      debugPrint('✅ Profile image uploaded: $url');
      return url;
    } catch (e) {
      debugPrint('❌ Error uploading profile image: $e');
      rethrow;
    }
  }

  /// Upload property images
  Future<List<String>> uploadPropertyImages({
    required String propertyId,
    required List<File> imageFiles,
  }) async {
    try {
      final List<String> urls = [];

      for (int i = 0; i < imageFiles.length; i++) {
        final ref = _storage
            .ref()
            .child('properties/$propertyId/images/image_$i.jpg');
        await ref.putFile(imageFiles[i]);
        final url = await ref.getDownloadURL();
        urls.add(url);
      }

      debugPrint('✅ Uploaded ${urls.length} property images');
      return urls;
    } catch (e) {
      debugPrint('❌ Error uploading property images: $e');
      rethrow;
    }
  }

  /// Upload single property image
  Future<String> uploadPropertyImage({
    required String propertyId,
    required File imageFile,
    String? fileName,
  }) async {
    try {
      final fileNameFinal = fileName ?? 'image_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child('properties/$propertyId/images/$fileNameFinal');
      await ref.putFile(imageFile);
      final url = await ref.getDownloadURL();
      debugPrint('✅ Property image uploaded: $url');
      return url;
    } catch (e) {
      debugPrint('❌ Error uploading property image: $e');
      rethrow;
    }
  }

  /// Upload ad banner image
  Future<String> uploadAdBanner({
    required String adId,
    required File imageFile,
  }) async {
    try {
      final ref = _storage.ref().child('ads/banners/$adId.jpg');
      await ref.putFile(imageFile);
      final url = await ref.getDownloadURL();
      debugPrint('✅ Ad banner uploaded: $url');
      return url;
    } catch (e) {
      debugPrint('❌ Error uploading ad banner: $e');
      rethrow;
    }
  }

  /// Delete file from Storage
  Future<void> deleteFile(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
      debugPrint('✅ File deleted: $url');
    } catch (e) {
      debugPrint('⚠️ Error deleting file: $e');
      // Don't throw - file might not exist
    }
  }

  /// Delete all property images
  Future<void> deletePropertyImages(String propertyId) async {
    try {
      final ref = _storage.ref().child('properties/$propertyId/images');
      final listResult = await ref.listAll();

      for (final item in listResult.items) {
        await item.delete();
      }

      debugPrint('✅ Deleted all images for property $propertyId');
    } catch (e) {
      debugPrint('⚠️ Error deleting property images: $e');
    }
  }

  /// Upload message attachment
  Future<String> uploadMessageAttachment({
    required String conversationId,
    required File imageFile,
    String? fileName,
  }) async {
    try {
      final fileNameFinal = fileName ?? '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child('conversations/$conversationId/attachments/$fileNameFinal');
      await ref.putFile(imageFile);
      final url = await ref.getDownloadURL();
      debugPrint('✅ Message attachment uploaded: $url');
      return url;
    } catch (e) {
      debugPrint('❌ Error uploading message attachment: $e');
      rethrow;
    }
  }

  /// Get download URL for a file
  Future<String> getDownloadURL(String path) async {
    try {
      final ref = _storage.ref().child(path);
      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint('❌ Error getting download URL: $e');
      rethrow;
    }
  }
}