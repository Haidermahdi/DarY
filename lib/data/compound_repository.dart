import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import '../models/compound.dart';
import '../core/utils/json_parsers.dart';

/// 🏙️ Compound Repository
/// Handles fetching compounds, units, and payment plans from Firestore
class CompoundRepository {
  CompoundRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  List<Compound>? _cachedCompounds;

  CollectionReference<Map<String, dynamic>> get _compoundsCollection =>
      _firestore.collection('compounds');

  CollectionReference<Map<String, dynamic>> get _unitsCollection =>
      _firestore.collection('compound_units');

  CollectionReference<Map<String, dynamic>> get _paymentPlansCollection =>
      _firestore.collection('compound_payment_plans');

  /// Fetch compounds with optional filters
  Future<List<Compound>> fetchCompounds({
    String? city,
    int? maxBedrooms,
    num? maxPrice,
    CompoundStatus? status,
    int limit = 20,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _compoundsCollection;

      if (city != null && city.isNotEmpty) {
        query = query.where('city', isEqualTo: city);
      }

      if (maxBedrooms != null) {
        query = query.where('min_bedrooms', isLessThanOrEqualTo: maxBedrooms);
      }

      if (maxPrice != null) {
        query = query.where('starting_price', isLessThanOrEqualTo: maxPrice);
      }

      if (status != null) {
        query = query.where('status', isEqualTo: status.firestoreValue);
      }

      query = query.orderBy('starting_price');

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      query = query.limit(limit);

      final snapshot = await query.get();
      
      if (snapshot.docs.isNotEmpty) {
        debugPrint('✅ Loaded ${snapshot.docs.length} compounds from Firestore');
        return snapshot.docs.map(Compound.fromFirestore).toList();
      } else {
        debugPrint('⚠️ No compounds in Firestore, loading from JSON...');
        return await _loadFromJson(
          city: city,
          maxBedrooms: maxBedrooms,
          maxPrice: maxPrice,
          status: status,
        );
      }
    } catch (e) {
      debugPrint('❌ Error fetching compounds: $e');
      debugPrint('⚠️ Falling back to JSON...');
      return await _loadFromJson(
        city: city,
        maxBedrooms: maxBedrooms,
        maxPrice: maxPrice,
        status: status,
      );
    }
  }

  /// Load compounds from JSON file (fallback)
  Future<List<Compound>> _loadFromJson({
    String? city,
    int? maxBedrooms,
    num? maxPrice,
    CompoundStatus? status,
  }) async {
    if (_cachedCompounds != null) {
      debugPrint('✅ Using cached compounds (${_cachedCompounds!.length} items)');
      var filtered = _cachedCompounds!;
      
      // Apply filters
      if (city != null && city.isNotEmpty) {
        filtered = filtered.where((c) => c.city == city).toList();
      }
      if (maxBedrooms != null) {
        filtered = filtered.where((c) => (c.minBedrooms ?? 0) <= maxBedrooms).toList();
      }
      if (maxPrice != null) {
        filtered = filtered.where((c) => (c.startingPrice ?? 0) <= maxPrice).toList();
      }
      if (status != null) {
        filtered = filtered.where((c) => c.status == status).toList();
      }
      
      return filtered;
    }

    try {
      final jsonString = await rootBundle.loadString('assets/seed_compounds.json');
      
      // Parse JSON in isolate to avoid blocking UI thread
      _cachedCompounds = await compute(parseCompounds, jsonString);
      
      var filtered = _cachedCompounds!;
      
      // Apply filters
      if (city != null && city.isNotEmpty) {
        filtered = filtered.where((c) => c.city == city).toList();
      }
      if (maxBedrooms != null) {
        filtered = filtered.where((c) => (c.minBedrooms ?? 0) <= maxBedrooms).toList();
      }
      if (maxPrice != null) {
        filtered = filtered.where((c) => (c.startingPrice ?? 0) <= maxPrice).toList();
      }
      if (status != null) {
        filtered = filtered.where((c) => c.status == status).toList();
      }
      
      debugPrint('✅ Loaded ${filtered.length} compounds from JSON (filtered from ${_cachedCompounds!.length})');
      return filtered;
    } catch (e) {
      debugPrint('❌ Error loading compounds from JSON: $e');
      return [];
    }
  }

  /// Watch compounds stream with filters
  Stream<List<Compound>> streamCompounds({
    String? city,
    int? maxBedrooms,
    num? maxPrice,
    CompoundStatus? status,
    int limit = 20,
  }) {
    try {
      Query<Map<String, dynamic>> query = _compoundsCollection;

      if (city != null && city.isNotEmpty) {
        query = query.where('city', isEqualTo: city);
      }

      if (maxBedrooms != null) {
        query = query.where('min_bedrooms', isLessThanOrEqualTo: maxBedrooms);
      }

      if (maxPrice != null) {
        query = query.where('starting_price', isLessThanOrEqualTo: maxPrice);
      }

      if (status != null) {
        query = query.where('status', isEqualTo: status.firestoreValue);
      }

      query = query.orderBy('starting_price').limit(limit);

      return query.snapshots().map((snapshot) {
        if (snapshot.docs.isNotEmpty) {
          return snapshot.docs.map(Compound.fromFirestore).toList();
        } else {
          // Fallback to JSON if no data in Firestore
          // Note: Stream doesn't support async fallback easily, so return empty
          // The fetchCompounds method will handle JSON fallback
          return <Compound>[];
        }
      });
    } catch (e) {
      debugPrint('❌ Error streaming compounds: $e');
      // Return empty stream on error, fallback will be handled by fetchCompounds
      return Stream.value([]);
    }
  }

  /// Fetch a single compound by ID
  Future<Compound?> getCompoundById(String id) async {
    try {
      final doc = await _compoundsCollection.doc(id).get();
      if (doc.exists) {
        return Compound.fromFirestore(doc);
      } else {
        // Fallback to JSON
        final compounds = await _loadFromJson();
        return compounds.firstWhere((c) => c.id == id, orElse: () => throw Exception('Not found'));
      }
    } catch (e) {
      debugPrint('❌ Error fetching compound $id: $e');
      // Try JSON fallback
      try {
        final compounds = await _loadFromJson();
        return compounds.firstWhere((c) => c.id == id, orElse: () => throw Exception('Not found'));
      } catch (_) {
        return null;
      }
    }
  }

  /// Fetch compound units with optional filters
  Future<List<CompoundUnit>> fetchUnits(
    String compoundId, {
    String status = 'available',
    int? minBedrooms,
    int? maxBedrooms,
    num? minArea,
    num? maxArea,
    num? minPrice,
    num? maxPrice,
    CompoundUnitType? type,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _unitsCollection
          .where('compound_id', isEqualTo: compoundId)
          .where('status', isEqualTo: status);

      if (minBedrooms != null) {
        query = query.where('bedrooms', isGreaterThanOrEqualTo: minBedrooms);
      }

      if (maxBedrooms != null) {
        query = query.where('bedrooms', isLessThanOrEqualTo: maxBedrooms);
      }

      if (minArea != null) {
        query = query.where('area', isGreaterThanOrEqualTo: minArea);
      }

      if (maxArea != null) {
        query = query.where('area', isLessThanOrEqualTo: maxArea);
      }

      if (minPrice != null) {
        query = query.where('price', isGreaterThanOrEqualTo: minPrice);
      }

      if (maxPrice != null) {
        query = query.where('price', isLessThanOrEqualTo: maxPrice);
      }

      if (type != null) {
        query = query.where('type', isEqualTo: type.firestoreValue);
      }

      final snapshot = await query.orderBy('price').get();
      
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map(CompoundUnit.fromFirestore).toList();
      } else {
        // Fallback to JSON
        try {
          final jsonString = await rootBundle.loadString('assets/seed_compounds.json');
          final Map<String, dynamic> jsonMap = json.decode(jsonString) as Map<String, dynamic>;
          final List<dynamic> unitsJson = jsonMap['units'] as List<dynamic>? ?? [];
          
          return unitsJson
              .where((unit) => unit['compound_id'] == compoundId)
              .map((json) => CompoundUnit.fromJson(json, json['id'] as String?))
              .toList();
        } catch (e) {
          debugPrint('❌ Error loading units from JSON: $e');
          return [];
        }
      }
    } catch (e) {
      debugPrint('❌ Error fetching units for compound $compoundId: $e');
      // Try JSON fallback
      try {
        final jsonString = await rootBundle.loadString('assets/seed_compounds.json');
        final Map<String, dynamic> jsonMap = json.decode(jsonString) as Map<String, dynamic>;
        final List<dynamic> unitsJson = jsonMap['units'] as List<dynamic>? ?? [];
        
        return unitsJson
            .where((unit) => unit['compound_id'] == compoundId)
            .map((json) => CompoundUnit.fromJson(json, json['id'] as String?))
            .toList();
      } catch (_) {
        return [];
      }
    }
  }

  /// Stream units for live updates
  Stream<List<CompoundUnit>> streamUnits(
    String compoundId, {
    String status = 'available',
  }) {
    Query<Map<String, dynamic>> query = _unitsCollection
        .where('compound_id', isEqualTo: compoundId)
        .where('status', isEqualTo: status)
        .orderBy('price');

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map(CompoundUnit.fromFirestore).toList();
    });
  }

  /// Fetch payment plans for compound
  Future<List<CompoundPaymentPlan>> fetchPaymentPlans(String compoundId) async {
    try {
      final snapshot = await _paymentPlansCollection
          .where('compound_id', isEqualTo: compoundId)
          .orderBy('down_payment_percent')
          .get();

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map(CompoundPaymentPlan.fromFirestore).toList();
      } else {
        // Fallback to JSON
        try {
          final jsonString = await rootBundle.loadString('assets/seed_compounds.json');
          final Map<String, dynamic> jsonMap = json.decode(jsonString) as Map<String, dynamic>;
          final List<dynamic> plansJson = jsonMap['paymentPlans'] as List<dynamic>? ?? [];
          
          return plansJson
              .where((plan) => plan['compound_id'] == compoundId)
              .map((json) => CompoundPaymentPlan.fromJson(json, json['id'] as String?))
              .toList();
        } catch (e) {
          debugPrint('❌ Error loading payment plans from JSON: $e');
          return [];
        }
      }
    } catch (e) {
      debugPrint('❌ Error fetching payment plans for $compoundId: $e');
      // Try JSON fallback
      try {
        final jsonString = await rootBundle.loadString('assets/seed_compounds.json');
        final Map<String, dynamic> jsonMap = json.decode(jsonString) as Map<String, dynamic>;
        final List<dynamic> plansJson = jsonMap['paymentPlans'] as List<dynamic>? ?? [];
        
        return plansJson
            .where((plan) => plan['compound_id'] == compoundId)
            .map((json) => CompoundPaymentPlan.fromJson(json, json['id'] as String?))
            .toList();
      } catch (_) {
        return [];
      }
    }
  }

  /// Stream payment plans for live updates
  Stream<List<CompoundPaymentPlan>> streamPaymentPlans(String compoundId) {
    final query = _paymentPlansCollection
        .where('compound_id', isEqualTo: compoundId)
        .orderBy('down_payment_percent');

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map(CompoundPaymentPlan.fromFirestore).toList();
    });
  }

  /// Search compounds by keyword
  Future<List<Compound>> searchCompounds(String queryText) async {
    if (queryText.isEmpty) return [];

    try {
      final snapshot = await _compoundsCollection
          .where('keywords', arrayContains: queryText.toLowerCase())
          .get();

      return snapshot.docs.map(Compound.fromFirestore).toList();
    } catch (e) {
      debugPrint('❌ Error searching compounds: $e');
      rethrow;
    }
  }
}
