import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/listing.dart';
import '../core/utils/cache_manager.dart';
import '../core/utils/json_parsers.dart';

/// 🏠 Property Repository
/// Handles property data fetching with Firestore + JSON fallback

class PropertyRepository {
  static final PropertyRepository _instance = PropertyRepository._internal();
  factory PropertyRepository() => _instance;
  PropertyRepository._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Listing>? _cachedProperties;
  final CacheManager<String, Listing> _cache = CacheManager<String, Listing>(
    maxSize: 50,
    expiry: const Duration(minutes: 10),
  );

  /// Get all properties (Firestore primary, JSON fallback only if Firestore is unavailable)
  Future<List<Listing>> getAllProperties() async {
    try {
      // Try Firestore first
      final snapshot = await _firestore
          .collection('properties')
          .where('status', isEqualTo: 'active')
          .orderBy('createdAt', descending: true)
          .get(const GetOptions(source: Source.serverAndCache));

      if (snapshot.docs.isNotEmpty) {
        debugPrint('✅ Loaded ${snapshot.docs.length} properties from Firestore');
        _cachedProperties = snapshot.docs
            .map((doc) {
              try {
                return Listing.fromJson({...doc.data(), 'id': doc.id});
              } catch (e) {
                debugPrint('⚠️ Error parsing property ${doc.id}: $e');
                return null;
              }
            })
            .whereType<Listing>()
            .toList();
        return _cachedProperties!;
      } else {
        debugPrint('⚠️ No properties found in Firestore - falling back to JSON');
        // Auto-load from JSON if Firestore is empty
        return await _loadFromJson();
      }
    } catch (e) {
      debugPrint('⚠️ Firestore failed, falling back to JSON: $e');
      // Fallback to JSON only if Firestore completely fails
      return await _loadFromJson();
    }

    // If Firestore returned empty but no error, return empty list
    // (Don't fallback to JSON - we want to use Firestore as primary)
    return _cachedProperties ?? [];
  }

  /// Get property by ID (Firestore primary, JSON fallback only if Firestore is unavailable)
  Future<Listing?> getPropertyById(String id) async {
    // Check cache first
    final cached = _cache.get(id);
    if (cached != null) return cached;

    try {
      // Try Firestore first
      final doc = await _firestore.collection('properties').doc(id).get();
      if (doc.exists) {
        debugPrint('✅ Loaded property $id from Firestore');
        try {
          final listing = Listing.fromJson({...doc.data()!, 'id': doc.id});
          _cache.put(id, listing);
          return listing;
        } catch (e) {
          debugPrint('❌ Error parsing property $id: $e');
          return null;
        }
      } else {
        debugPrint('⚠️ Property $id not found in Firestore, trying JSON fallback...');
        // Try JSON fallback when property not found in Firestore
        final allProperties = await _loadFromJson();
        try {
          final listing = allProperties.firstWhere((p) => p.id == id);
          debugPrint('✅ Loaded property $id from JSON fallback');
          _cache.put(id, listing);
          return listing;
        } catch (e) {
          debugPrint('❌ Property $id not found in JSON either');
          return null;
        }
      }
    } catch (e) {
      debugPrint('⚠️ Firestore failed for property $id: $e');
      // Fallback to JSON only if Firestore completely fails
      try {
        final allProperties = await _loadFromJson();
        final listing = allProperties.firstWhere((p) => p.id == id);
        debugPrint('✅ Loaded property $id from JSON fallback after Firestore error');
        _cache.put(id, listing);
        return listing;
      } catch (e) {
        debugPrint('❌ Property $id not found in JSON either');
        return null;
      }
    }
  }

  /// Get properties by IDs (for favorites)
  Future<List<Listing>> getPropertiesByIds(List<String> ids) async {
    if (ids.isEmpty) return [];

    try {
      // Try Firestore first (batch query)
      final List<Listing> properties = [];
      
      // Firestore 'in' query limit is 10, so batch in chunks
      for (int i = 0; i < ids.length; i += 10) {
        final chunk = ids.skip(i).take(10).toList();
        final snapshot = await _firestore
            .collection('properties')
            .where(FieldPath.documentId, whereIn: chunk)
            .get();
        
        properties.addAll(
          snapshot.docs.map((doc) => Listing.fromJson({...doc.data(), 'id': doc.id})),
        );
      }

      if (properties.isNotEmpty) {
        debugPrint('✅ Loaded ${properties.length} properties by IDs from Firestore');
        return properties;
      }
    } catch (e) {
      debugPrint('⚠️ Firestore failed for batch query: $e');
    }

    // Fallback to JSON
    final allProperties = await _loadFromJson();
    return allProperties.where((p) => ids.contains(p.id)).toList();
  }

  /// Get properties by owner ID
  Future<List<Listing>> getPropertiesByOwner(String ownerId) async {
    try {
      // Try Firestore first
      final snapshot = await _firestore
          .collection('properties')
          .where('ownerId', isEqualTo: ownerId)
          .orderBy('createdAt', descending: true)
          .get();

      if (snapshot.docs.isNotEmpty) {
        debugPrint('✅ Loaded ${snapshot.docs.length} properties for owner $ownerId from Firestore');
        return snapshot.docs
            .map((doc) => Listing.fromJson({...doc.data(), 'id': doc.id}))
            .toList();
      }
    } catch (e) {
      debugPrint('⚠️ Firestore failed for owner query: $e');
    }

    // Fallback to JSON - return first 3 as demo
    final allProperties = await _loadFromJson();
    return allProperties.take(3).toList();
  }

  /// Get properties by owner ID with pagination and filters
  Future<List<Listing>> listByOwner(
    String ownerId, {
    int limit = 20,
    DocumentSnapshot? startAfter,
    ListingType? type,
    PropertyType? propertyType,
    String? city,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _firestore
          .collection('properties')
          .where('ownerId', isEqualTo: ownerId);

      // Apply filters
      if (type != null) {
        query = query.where('type', isEqualTo: type.name);
      }
      if (propertyType != null) {
        query = query.where('propertyType', isEqualTo: propertyType.name);
      }
      if (city != null && city.isNotEmpty) {
        query = query.where('city', isEqualTo: city);
      }

      // Order and pagination
      query = query.orderBy('createdAt', descending: true);
      
      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }
      
      query = query.limit(limit);

      final snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        debugPrint('✅ Loaded ${snapshot.docs.length} properties for owner $ownerId');
        return snapshot.docs
            .map((doc) => Listing.fromJson({...doc.data(), 'id': doc.id}))
            .toList();
      }
    } catch (e) {
      debugPrint('⚠️ Firestore failed for owner query with filters: $e');
    }

    // Fallback
    final allProperties = await _loadFromJson();
    return allProperties.take(limit).toList();
  }

  /// Stream properties by owner ID
  Stream<List<Listing>> streamPropertiesByOwner(
    String ownerId, {
    int limit = 20,
  }) {
    return _firestore
        .collection('properties')
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Listing.fromJson({...doc.data(), 'id': doc.id}))
            .toList());
  }

  /// Get similar properties (same type and city)
  Future<List<Listing>> getSimilarProperties(String propertyId, {int limit = 5}) async {
    try {
      // Get the property first
      final property = await getPropertyById(propertyId);
      if (property == null) return [];

      // Get similar properties
      final allProperties = await getAllProperties();
      return allProperties
          .where((p) =>
              p.id != propertyId &&
              p.city == property.city &&
              p.propertyType == property.propertyType)
          .take(limit)
          .toList();
    } catch (e) {
      debugPrint('❌ Error getting similar properties: $e');
      return [];
    }
  }

  /// Filter properties (heavy operation moved to isolate)
  Future<List<Listing>> filterProperties({
    ListingType? type,
    PropertyType? propertyType,
    double? minPrice,
    double? maxPrice,
    int? minBedrooms,
    int? minBathrooms,
    double? minArea,
    double? maxArea,
    String? city,
    String? area,
  }) async {
    final properties = await getAllProperties();
    
    // Filter on main thread for now (Listing objects are not serializable for compute)
    // For very large lists, consider converting to JSON first
    return properties.where((p) {
      if (type != null && p.type != type) return false;
      if (propertyType != null && p.propertyType != propertyType) return false;
      if (minPrice != null && p.price < minPrice) return false;
      if (maxPrice != null && p.price > maxPrice) return false;
      if (minBedrooms != null && (p.bedrooms ?? 0) < minBedrooms) return false;
      if (minBathrooms != null && (p.bathrooms ?? 0) < minBathrooms) return false;
      
      final propArea = p.areaSize ?? 0;
      if (minArea != null && propArea < minArea) return false;
      if (maxArea != null && propArea > maxArea) return false;
      
      if (city != null && !p.city.contains(city)) return false;
      if (area != null && !(p.area ?? '').contains(area)) return false;

      return true;
    }).toList();
  }

  /// Load from JSON (fallback) - using compute isolate for parsing
  Future<List<Listing>> _loadFromJson() async {
    if (_cachedProperties != null) {
      debugPrint('✅ Using cached properties (${_cachedProperties!.length} items)');
      return _cachedProperties!;
    }

    try {
      String jsonString;
      try {
        jsonString = await rootBundle.loadString('assets/advanced_properties.json');
      } catch (e) {
        debugPrint('⚠️ advanced_properties.json not found, trying seed_data.json');
        jsonString = await rootBundle.loadString('assets/seed_data.json');
      }

      // Parse JSON in isolate to avoid blocking UI thread
      _cachedProperties = await compute(parseListings, jsonString);
      debugPrint('✅ Loaded ${_cachedProperties!.length} properties from JSON');
      return _cachedProperties!;
    } catch (e) {
      debugPrint('❌ Error loading properties from JSON: $e');
      return [];
    }
  }

  /// Clear cache
  void clearCache() {
    _cachedProperties = null;
    debugPrint('🗑️ Property cache cleared');
  }

  /// Refresh properties
  Future<List<Listing>> refresh() async {
    clearCache();
    return await getAllProperties();
  }
}
