import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/listing.dart';
import 'test_accounts_service.dart';

/// 🔄 Firestore Migration Service
/// Migrates data from JSON files to Firestore collections

class FirestoreMigrationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Migrate properties from JSON to Firestore
  Future<void> migrateProperties({bool overwrite = false}) async {
    try {
      debugPrint('🔄 Starting properties migration...');
      
      // Load JSON data
      String jsonString;
      try {
        jsonString = await rootBundle.loadString('assets/advanced_properties.json');
      } catch (e) {
        debugPrint('❌ advanced_properties.json not found, trying seed_data.json');
        jsonString = await rootBundle.loadString('assets/seed_data.json');
      }

      final jsonData = json.decode(jsonString);
      final jsonList = jsonData is List ? jsonData : (jsonData['properties'] as List);

      debugPrint('📦 Found ${jsonList.length} properties in JSON');

      int successCount = 0;
      int skipCount = 0;
      int errorCount = 0;

      // Batch write (max 500 operations per batch)
      final batch = _firestore.batch();
      int batchCount = 0;

      for (var jsonItem in jsonList) {
        try {
          final listing = Listing.fromJson(jsonItem);
          
          // Check if document already exists
          if (!overwrite) {
            final docRef = _firestore.collection('properties').doc(listing.id);
            final doc = await docRef.get();
            if (doc.exists) {
              skipCount++;
              debugPrint('⏭️ Skipping ${listing.id} (already exists)');
              continue;
            }
          }

          // Convert Listing to Firestore document
          final docData = _listingToFirestore(listing);
          
          final docRef = _firestore.collection('properties').doc(listing.id);
          batch.set(docRef, docData, SetOptions(merge: overwrite));
          
          batchCount++;
          
          // Commit batch if it reaches 500 operations
          if (batchCount >= 500) {
            await batch.commit();
            debugPrint('✅ Committed batch of $batchCount properties');
            batchCount = 0;
          }
          
          successCount++;
        } catch (e) {
          errorCount++;
          debugPrint('❌ Error migrating property ${jsonItem['id']}: $e');
        }
      }

      // Commit remaining batch
      if (batchCount > 0) {
        await batch.commit();
        debugPrint('✅ Committed final batch of $batchCount properties');
      }

      debugPrint('✅ Migration completed!');
      debugPrint('   - Success: $successCount');
      debugPrint('   - Skipped: $skipCount');
      debugPrint('   - Errors: $errorCount');
    } catch (e) {
      debugPrint('❌ Migration failed: $e');
      rethrow;
    }
  }

  /// Convert Listing model to Firestore document
  Map<String, dynamic> _listingToFirestore(Listing listing) {
    return {
      'title': listing.title,
      'titleEn': listing.titleEn,
      'description': listing.description,
      'price': listing.price,
      'rentPrice': listing.rentPrice,
      'type': listing.type.value, // 'sale' or 'rent'
      'propertyType': listing.propertyType.value, // 'apartment', 'house', etc.
      'status': listing.status.value, // 'active', 'paused', 'closed'
      'city': listing.city,
      'area': listing.area,
      'locationText': listing.locationText,
      'latitude': listing.latitude,
      'longitude': listing.longitude,
      'bedrooms': listing.bedrooms ?? 0,
      'bathrooms': listing.bathrooms ?? 0,
      'areaSize': listing.areaSize ?? 0,
      'furnished': listing.furnished,
      'amenities': listing.amenities,
      'images': listing.images,
      'videos': listing.videos ?? [],
      'ownerId': listing.ownerId,
      'verified': listing.verified ?? false,
      'featured': listing.featured ?? false,
      'source': listing.source.value,
      'viewCount': listing.viewCount,
      'buildYear': listing.buildYear,
      'hasParking': listing.hasParking,
      'hasAC': listing.hasAC,
      'hasGarden': listing.hasGarden,
      'hasPool': listing.hasPool,
      'hasSecurity': listing.hasSecurity,
      'hasElevator': listing.hasElevator,
      'hasBalcony': listing.hasBalcony,
      'createdAt': Timestamp.fromDate(listing.createdAt),
      'updatedAt': Timestamp.fromDate(listing.updatedAt),
    };
  }

  /// Initialize default plans
  Future<void> initializePlans() async {
    try {
      debugPrint('🔄 Initializing plans...');

      final plans = [
        {
          'id': 'free',
          'title': 'خطة مجانية',
          'titleEn': 'Free Plan',
          'price': 0,
          'currency': 'IQD',
          'maxListings': 3,
          'maxImagesPerListing': 5,
          'features': ['عرض أساسي', '5 صور لكل عقار'],
          'featuresEn': ['Basic listing', '5 images per property'],
          'active': true,
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'id': 'pro',
          'title': 'خطة برو',
          'titleEn': 'Pro Plan',
          'price': 25000,
          'currency': 'IQD',
          'maxListings': 20,
          'maxImagesPerListing': 20,
          'features': ['عرض مميز', '20 صورة لكل عقار', 'تحليل الأداء', 'دعم فني'],
          'featuresEn': ['Featured listing', '20 images per property', 'Performance analytics', 'Support'],
          'active': true,
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'id': 'agency',
          'title': 'خطة وكالة',
          'titleEn': 'Agency Plan',
          'price': 100000,
          'currency': 'IQD',
          'maxListings': -1, // Unlimited
          'maxImagesPerListing': 50,
          'features': ['عرض مميز', 'عدد غير محدود من العقارات', '50 صورة لكل عقار', 'تحليل متقدم', 'دعم فني مخصص'],
          'featuresEn': ['Featured listing', 'Unlimited properties', '50 images per property', 'Advanced analytics', 'Dedicated support'],
          'active': true,
          'createdAt': FieldValue.serverTimestamp(),
        },
      ];

      final batch = _firestore.batch();
      for (var plan in plans) {
        final docRef = _firestore.collection('plans').doc(plan['id'] as String);
        batch.set(docRef, plan, SetOptions(merge: true));
      }

      await batch.commit();
      debugPrint('✅ Plans initialized successfully');
    } catch (e) {
      debugPrint('❌ Error initializing plans: $e');
      rethrow;
    }
  }

  /// Initialize stats collection
  Future<void> initializeStats() async {
    try {
      debugPrint('🔄 Initializing stats...');

      final statsRef = _firestore.collection('stats').doc('overview');
      await statsRef.set({
        'totalUsers': 0,
        'totalProperties': 0,
        'activeProperties': 0,
        'totalConversations': 0,
        'activeChats': 0,
        'totalFavorites': 0,
        'lastUpdated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      debugPrint('✅ Stats initialized successfully');
    } catch (e) {
      debugPrint('❌ Error initializing stats: $e');
      rethrow;
    }
  }

  /// Run full migration
  Future<void> runFullMigration({bool overwrite = false}) async {
    try {
      debugPrint('🚀 Starting full migration...');
      
      await initializePlans();
      await initializeStats();
      await migrateProperties(overwrite: overwrite);
      
      debugPrint('✅ Full migration completed successfully!');
    } catch (e) {
      debugPrint('❌ Full migration failed: $e');
      rethrow;
    }
  }

  /// Create test accounts (admin, agent, user)
  Future<void> createTestAccounts() async {
    try {
      debugPrint('🔄 Creating test accounts...');
      
      final testAccountsService = TestAccountsService();
      await testAccountsService.createTestAccounts();
      
      debugPrint('✅ Test accounts created successfully!');
    } catch (e) {
      debugPrint('❌ Error creating test accounts: $e');
      rethrow;
    }
  }
}
