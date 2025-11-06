import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/agency.dart';

/// 🏢 Agency Repository
/// Handles Firestore operations for agencies/agents
class AgencyRepository {
  final FirebaseFirestore _firestore;
  List<Agency>? _cachedAgencies;

  AgencyRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Get all agencies with optional filters and pagination
  Future<List<Agency>> getAgencies({
    String? query,
    String? city,
    AgencyType? type,
    bool? verified,
    int limit = 20,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      Query<Map<String, dynamic>> ref = _firestore.collection('agencies');

      // Apply filters
      if (city != null && city.isNotEmpty) {
        ref = ref.where('city', isEqualTo: city);
      }

      if (type != null) {
        ref = ref.where('type', isEqualTo: type.name);
      }

      if (verified != null) {
        ref = ref.where('verified', isEqualTo: verified);
      }

      // Search by keywords (if query provided)
      if (query != null && query.trim().isNotEmpty) {
        final searchTerm = query.trim().toLowerCase();
        ref = ref.where('keywords', arrayContains: searchTerm);
      }

      // Order by listings count (most popular first)
      ref = ref.orderBy('listings_count', descending: true);

      // Pagination
      if (startAfter != null) {
        ref = ref.startAfterDocument(startAfter);
      }

      ref = ref.limit(limit);

      final snapshot = await ref.get();
      
      if (snapshot.docs.isNotEmpty) {
        debugPrint('✅ Loaded ${snapshot.docs.length} agencies from Firestore');
        return snapshot.docs.map((doc) => Agency.fromFirestore(doc)).toList();
      } else {
        debugPrint('⚠️ No agencies in Firestore, loading from JSON...');
        return await _loadFromJson();
      }
    } catch (e) {
      debugPrint('❌ Error fetching agencies from Firestore: $e');
      debugPrint('⚠️ Falling back to JSON...');
      return await _loadFromJson();
    }
  }

  /// Load agencies from JSON file (fallback)
  Future<List<Agency>> _loadFromJson() async {
    if (_cachedAgencies != null) {
      debugPrint('✅ Using cached agencies (${_cachedAgencies!.length} items)');
      return _cachedAgencies!;
    }

    try {
      final jsonString = await rootBundle.loadString('assets/seed_agencies.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      
      _cachedAgencies = jsonList.map((json) => Agency.fromJson(json)).toList();
      debugPrint('✅ Loaded ${_cachedAgencies!.length} agencies from JSON');
      return _cachedAgencies!;
    } catch (e) {
      debugPrint('❌ Error loading agencies from JSON: $e');
      return [];
    }
  }

  /// Search agencies by keywords (simplified - for better search use Algolia)
  Future<List<Agency>> searchAgencies(String query, {int limit = 20}) async {
    if (query.trim().isEmpty) {
      return getAgencies(limit: limit);
    }

    try {
      final searchTerm = query.trim().toLowerCase();
      
      final snapshot = await _firestore
          .collection('agencies')
          .where('keywords', arrayContains: searchTerm)
          .orderBy('verified', descending: true)
          .orderBy('listings_count', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => Agency.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('❌ Error searching agencies: $e');
      // Fallback: get all and filter locally
      return _localSearch(query, limit);
    }
  }

  /// Local search fallback
  Future<List<Agency>> _localSearch(String query, int limit) async {
    try {
      final snapshot = await _firestore
          .collection('agencies')
          .orderBy('listings_count', descending: true)
          .limit(100)
          .get();

      final allAgencies = snapshot.docs.map((doc) => Agency.fromFirestore(doc)).toList();
      final searchLower = query.toLowerCase();

      return allAgencies.where((agency) {
        return agency.nameAr.toLowerCase().contains(searchLower) ||
            agency.nameEn.toLowerCase().contains(searchLower) ||
            agency.city.toLowerCase().contains(searchLower) ||
            agency.keywords.any((k) => k.contains(searchLower));
      }).take(limit).toList();
    } catch (e) {
      debugPrint('❌ Error in local search: $e');
      return [];
    }
  }

  /// Get agency by ID
  Future<Agency?> getAgency(String id) async {
    try {
      final doc = await _firestore.collection('agencies').doc(id).get();
      if (doc.exists) {
        return Agency.fromFirestore(doc);
      }
      
      // Fallback to JSON
      debugPrint('⚠️ Agency $id not found in Firestore, trying JSON...');
      final allAgencies = await _loadFromJson();
      try {
        return allAgencies.firstWhere((a) => a.id == id);
      } catch (e) {
        debugPrint('❌ Agency $id not found in JSON either');
        return null;
      }
    } catch (e) {
      debugPrint('❌ Error fetching agency: $e');
      // Fallback to JSON
      try {
        final allAgencies = await _loadFromJson();
        return allAgencies.firstWhere((a) => a.id == id);
      } catch (e) {
        return null;
      }
    }
  }

  /// Stream agency
  Stream<Agency?> streamAgency(String id) {
    return _firestore
        .collection('agencies')
        .doc(id)
        .snapshots()
        .map((doc) => doc.exists ? Agency.fromFirestore(doc) : null);
  }

  /// Get agencies by city
  Future<List<Agency>> getAgenciesByCity(String city, {int limit = 20}) async {
    try {
      final snapshot = await _firestore
          .collection('agencies')
          .where('city', isEqualTo: city)
          .orderBy('listings_count', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => Agency.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('❌ Error fetching agencies by city: $e');
      return [];
    }
  }

  /// Get verified agencies
  Future<List<Agency>> getVerifiedAgencies({int limit = 20}) async {
    try {
      final snapshot = await _firestore
          .collection('agencies')
          .where('verified', isEqualTo: true)
          .orderBy('listings_count', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => Agency.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('❌ Error fetching verified agencies: $e');
      return [];
    }
  }

  /// Get top agencies (by listings count)
  Future<List<Agency>> getTopAgencies({int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection('agencies')
          .orderBy('listings_count', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => Agency.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('❌ Error fetching top agencies: $e');
      return [];
    }
  }

  /// Get all unique cities
  Future<List<String>> getCities() async {
    try {
      final snapshot = await _firestore.collection('agencies').get();
      if (snapshot.docs.isNotEmpty) {
        final cities = <String>{};
        for (var doc in snapshot.docs) {
          final data = doc.data();
          if (data['city'] != null) {
            cities.add(data['city'] as String);
          }
        }
        return cities.toList()..sort();
      }
      
      // Fallback to JSON
      final agencies = await _loadFromJson();
      final cities = agencies.map((a) => a.city).toSet().toList();
      cities.sort();
      return cities;
    } catch (e) {
      debugPrint('❌ Error fetching cities: $e');
      // Fallback to JSON
      try {
        final agencies = await _loadFromJson();
        final cities = agencies.map((a) => a.city).toSet().toList();
        cities.sort();
        return cities;
      } catch (e) {
        return [];
      }
    }
  }

  /// Count total agencies
  Future<int> countAgencies() async {
    try {
      final snapshot = await _firestore.collection('agencies').count().get();
      return snapshot.count ?? 0;
    } catch (e) {
      debugPrint('❌ Error counting agencies: $e');
      return 0;
    }
  }

  /// Create/Update agency (admin only)
  Future<void> saveAgency(Agency agency) async {
    try {
      await _firestore.collection('agencies').doc(agency.id).set(
            agency.toFirestore(),
            SetOptions(merge: true),
          );
    } catch (e) {
      debugPrint('❌ Error saving agency: $e');
      rethrow;
    }
  }

  /// Delete agency (admin only)
  Future<void> deleteAgency(String id) async {
    try {
      await _firestore.collection('agencies').doc(id).delete();
    } catch (e) {
      debugPrint('❌ Error deleting agency: $e');
      rethrow;
    }
  }

  /// Increment listings count
  Future<void> incrementListingsCount(String agencyId) async {
    try {
      await _firestore.collection('agencies').doc(agencyId).update({
        'listings_count': FieldValue.increment(1),
      });
    } catch (e) {
      debugPrint('❌ Error incrementing listings count: $e');
    }
  }

  /// Decrement listings count
  Future<void> decrementListingsCount(String agencyId) async {
    try {
      await _firestore.collection('agencies').doc(agencyId).update({
        'listings_count': FieldValue.increment(-1),
      });
    } catch (e) {
      debugPrint('❌ Error decrementing listings count: $e');
    }
  }
}

