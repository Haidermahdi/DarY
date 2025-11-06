import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/listing.dart';
import '../models/agency.dart';
import '../models/compound.dart';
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

  /// Seed agencies from JSON
  Future<void> seedAgencies({bool overwrite = false}) async {
    try {
      debugPrint('🔄 Starting agencies seeding...');

      // Load JSON data
      final jsonString = await rootBundle.loadString('assets/seed_agencies.json');
      final List<dynamic> jsonList = json.decode(jsonString);

      debugPrint('📦 Found ${jsonList.length} agencies in JSON');

      int successCount = 0;
      int skipCount = 0;
      int errorCount = 0;

      // Batch write
      final batch = _firestore.batch();
      int batchCount = 0;

      for (var jsonItem in jsonList) {
        try {
          final agency = Agency.fromJson(jsonItem);

          // Check if document already exists
          if (!overwrite) {
            final docRef = _firestore.collection('agencies').doc(agency.id);
            final doc = await docRef.get();
            if (doc.exists) {
              skipCount++;
              debugPrint('⏭️ Skipping ${agency.id} (already exists)');
              continue;
            }
          }

          // Convert Agency to Firestore document
          final docData = agency.toFirestore();

          final docRef = _firestore.collection('agencies').doc(agency.id);
          batch.set(docRef, docData, SetOptions(merge: overwrite));

          batchCount++;

          // Commit batch if it reaches 500 operations
          if (batchCount >= 500) {
            await batch.commit();
            debugPrint('✅ Committed batch of $batchCount agencies');
            batchCount = 0;
          }

          successCount++;
        } catch (e) {
          errorCount++;
          debugPrint('❌ Error seeding agency ${jsonItem['id']}: $e');
        }
      }

      // Commit remaining batch
      if (batchCount > 0) {
        await batch.commit();
        debugPrint('✅ Committed final batch of $batchCount agencies');
      }

      debugPrint('✅ Agencies seeding completed!');
      debugPrint('   - Success: $successCount');
      debugPrint('   - Skipped: $skipCount');
      debugPrint('   - Errors: $errorCount');
    } catch (e) {
      debugPrint('❌ Agencies seeding failed: $e');
      rethrow;
    }
  }

  Future<void> seedCompounds({bool overwrite = false}) async {
    try {
      debugPrint('🔄 Starting compounds seeding...');

      final jsonString = await rootBundle.loadString('assets/seed_compounds.json');
      final Map<String, dynamic> jsonMap = json.decode(jsonString) as Map<String, dynamic>;

      final List<dynamic> companies = jsonMap['companies'] as List<dynamic>? ?? [];
      final List<dynamic> compounds = jsonMap['compounds'] as List<dynamic>? ?? [];
      final List<dynamic> units = jsonMap['units'] as List<dynamic>? ?? [];
      final List<dynamic> paymentPlans = jsonMap['paymentPlans'] as List<dynamic>? ?? [];

      debugPrint('🏢 Companies: ${companies.length} | 🏙️ Compounds: ${compounds.length} | 🏘️ Units: ${units.length} | 💳 Plans: ${paymentPlans.length}');

      // Seed companies (developers)
      for (final company in companies) {
        final companyId = company['id'] as String?;
        if (companyId == null || companyId.isEmpty) continue;

        final docRef = _firestore.collection('companies').doc(companyId);
        if (!overwrite) {
          final doc = await docRef.get();
          if (doc.exists) {
            debugPrint('⏭️ Skipping company $companyId (already exists)');
            continue;
          }
        }

        final data = {
          'name': company['name'],
          'type': company['type'] ?? 'developer',
          'logoUrl': company['logoUrl'],
          'phone': company['phone'],
          'whatsapp': company['whatsapp'],
          'email': company['email'],
          'website': company['website'],
          'city': company['city'],
          'ratingAvg': company['ratingAvg'],
          'createdAt': FieldValue.serverTimestamp(),
        };

        await docRef.set(data, SetOptions(merge: overwrite));
      }

      // Seed compounds
      for (final item in compounds) {
        final compoundId = item['id'] as String?;
        if (compoundId == null || compoundId.isEmpty) continue;

        final docRef = _firestore.collection('compounds').doc(compoundId);
        if (!overwrite) {
          final doc = await docRef.get();
          if (doc.exists) {
            debugPrint('⏭️ Skipping compound $compoundId (already exists)');
            continue;
          }
        }

        final status = CompoundStatus.fromString(item['status'] as String?);

        final data = {
          'name_ar': item['name_ar'] ?? item['name'],
          'name_en': item['name_en'] ?? item['name'],
          'company_id': item['company_id'],
          'city': item['city'],
          'area_name': item['area_name'],
          'cover_image': item['cover_image'],
          'gallery': item['gallery'] ?? [],
          'amenities': item['amenities'] ?? [],
          'status': status.firestoreValue,
          'description': item['description'],
          'starting_price': item['starting_price'],
          'currency': item['currency'] ?? 'USD',
          'min_area': item['min_area'],
          'max_area': item['max_area'],
          'min_bedrooms': item['min_bedrooms'],
          'max_bedrooms': item['max_bedrooms'],
          'min_bathrooms': item['min_bathrooms'],
          'max_bathrooms': item['max_bathrooms'],
          'delivery_date': _toTimestamp(item['delivery_date']),
          'created_at': FieldValue.serverTimestamp(),
          'updated_at': FieldValue.serverTimestamp(),
        };

        await docRef.set(data, SetOptions(merge: overwrite));
      }

      // Seed units
      for (final unit in units) {
        final unitId = unit['id'] as String?;
        if (unitId == null || unitId.isEmpty) continue;

        final docRef = _firestore.collection('compound_units').doc(unitId);
        if (!overwrite) {
          final doc = await docRef.get();
          if (doc.exists) {
            debugPrint('⏭️ Skipping unit $unitId (already exists)');
            continue;
          }
        }

        final type = CompoundUnitType.fromString(unit['type'] as String?);

        final data = {
          'compound_id': unit['compound_id'],
          'type': type.firestoreValue,
          'area': unit['area'],
          'area_unit': unit['area_unit'] ?? 'm2',
          'bedrooms': unit['bedrooms'],
          'bathrooms': unit['bathrooms'],
          'price': unit['price'],
          'currency': unit['currency'] ?? 'USD',
          'status': unit['status'] ?? 'available',
          'floor': unit['floor'],
          'has_parking': unit['has_parking'] ?? false,
          'images': unit['images'] ?? [],
          'finishing': unit['finishing'],
          'notes': unit['notes'],
          'created_at': FieldValue.serverTimestamp(),
        };

        await docRef.set(data, SetOptions(merge: overwrite));
      }

      // Seed payment plans
      for (final plan in paymentPlans) {
        final planId = plan['id'] as String?;
        if (planId == null || planId.isEmpty) continue;

        final docRef = _firestore.collection('compound_payment_plans').doc(planId);
        if (!overwrite) {
          final doc = await docRef.get();
          if (doc.exists) {
            debugPrint('⏭️ Skipping payment plan $planId (already exists)');
            continue;
          }
        }

        final data = {
          'compound_id': plan['compound_id'],
          'down_payment_percent': plan['down_payment_percent'],
          'monthly_installment': plan['monthly_installment'],
          'number_of_months': plan['number_of_months'],
          'delivery_payment_percent': plan['delivery_payment_percent'],
          'bank_partner': plan['bank_partner'],
          'cash_discount_percent': plan['cash_discount_percent'],
          'notes': plan['notes'],
          'created_at': FieldValue.serverTimestamp(),
          'updated_at': FieldValue.serverTimestamp(),
        };

        await docRef.set(data, SetOptions(merge: overwrite));
      }

      debugPrint('✅ Compounds seeding completed!');
    } catch (e) {
      debugPrint('❌ Compounds seeding failed: $e');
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
      await seedAgencies(overwrite: overwrite);
      await seedCompounds(overwrite: overwrite);
      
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

Timestamp? _toTimestamp(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value;
  if (value is int) {
    return Timestamp.fromMillisecondsSinceEpoch(value);
  }
  if (value is String) {
    final date = DateTime.tryParse(value);
    if (date != null) {
      return Timestamp.fromDate(date);
    }
  }
  return null;
}
