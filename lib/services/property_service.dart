import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/listing.dart';

/// 🏠 Property Service
/// Full CRUD operations for properties with Firestore

class PropertyService {
  final FirebaseFirestore _firestore;

  PropertyService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Get all properties (with optional filters)
  Future<List<Listing>> getAllProperties({
    ListingType? type,
    PropertyType? propertyType,
    String? city,
    bool? featured,
    int? limit,
  }) async {
    try {
      Query query = _firestore.collection('properties');

      // Apply filters
      if (type != null) {
        query = query.where('type', isEqualTo: type.value);
      }
      if (propertyType != null) {
        query = query.where('propertyType', isEqualTo: propertyType.value);
      }
      if (city != null) {
        query = query.where('city', isEqualTo: city);
      }
      if (featured != null) {
        query = query.where('featured', isEqualTo: featured);
      }

      // Always filter by active status
      query = query.where('status', isEqualTo: 'active');

      // Order by creation date
      query = query.orderBy('createdAt', descending: true);

      // Apply limit if specified
      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();

      return snapshot.docs.map((doc) {
        return Listing.fromJson({...doc.data(), 'id': doc.id});
      }).toList();
    } catch (e) {
      debugPrint('❌ Error getting properties: $e');
      return [];
    }
  }

  /// Get property by ID
  Future<Listing?> getPropertyById(String id) async {
    try {
      final doc = await _firestore.collection('properties').doc(id).get();
      if (!doc.exists) return null;

      return Listing.fromJson({...doc.data()!, 'id': doc.id});
    } catch (e) {
      debugPrint('❌ Error getting property $id: $e');
      return null;
    }
  }

  /// Stream of properties (real-time updates)
  Stream<List<Listing>> watchProperties({
    ListingType? type,
    PropertyType? propertyType,
    String? city,
    bool? featured,
    int? limit,
  }) {
    Query query = _firestore.collection('properties');

    if (type != null) {
      query = query.where('type', isEqualTo: type.value);
    }
    if (propertyType != null) {
      query = query.where('propertyType', isEqualTo: propertyType.value);
    }
    if (city != null) {
      query = query.where('city', isEqualTo: city);
    }
    if (featured != null) {
      query = query.where('featured', isEqualTo: featured);
    }

    query = query.where('status', isEqualTo: 'active');
    query = query.orderBy('createdAt', descending: true);

    if (limit != null) {
      query = query.limit(limit);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Listing.fromJson({...doc.data(), 'id': doc.id});
      }).toList();
    });
  }

  /// Get properties by owner ID
  Future<List<Listing>> getPropertiesByOwner(String ownerId) async {
    try {
      final snapshot = await _firestore
          .collection('properties')
          .where('ownerId', isEqualTo: ownerId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return Listing.fromJson({...doc.data()!, 'id': doc.id});
      }).toList();
    } catch (e) {
      debugPrint('❌ Error getting properties by owner: $e');
      return [];
    }
  }

  /// Create a new property
  Future<String> createProperty({
    required String ownerId,
    required Listing listing,
  }) async {
    try {
      final docRef = _firestore.collection('properties').doc(listing.id);
      final listingData = _listingToFirestore(listing);
      listingData['ownerId'] = ownerId;
      listingData['createdAt'] = FieldValue.serverTimestamp();
      listingData['updatedAt'] = FieldValue.serverTimestamp();

      await docRef.set(listingData);
      debugPrint('✅ Property created: ${listing.id}');
      return listing.id;
    } catch (e) {
      debugPrint('❌ Error creating property: $e');
      rethrow;
    }
  }

  /// Update an existing property
  Future<void> updateProperty({
    required String propertyId,
    required String ownerId,
    required Map<String, dynamic> updates,
  }) async {
    try {
      // Verify ownership
      final doc = await _firestore.collection('properties').doc(propertyId).get();
      if (!doc.exists) {
        throw Exception('Property not found');
      }
      if (doc.data()!['ownerId'] != ownerId) {
        throw Exception('Unauthorized: Not the owner');
      }

      updates['updatedAt'] = FieldValue.serverTimestamp();
      await _firestore.collection('properties').doc(propertyId).update(updates);
      debugPrint('✅ Property updated: $propertyId');
    } catch (e) {
      debugPrint('❌ Error updating property: $e');
      rethrow;
    }
  }

  /// Delete a property
  Future<void> deleteProperty({
    required String propertyId,
    required String ownerId,
  }) async {
    try {
      // Verify ownership
      final doc = await _firestore.collection('properties').doc(propertyId).get();
      if (!doc.exists) {
        throw Exception('Property not found');
      }
      if (doc.data()!['ownerId'] != ownerId) {
        throw Exception('Unauthorized: Not the owner');
      }

      // Soft delete: mark as closed instead of deleting
      await _firestore.collection('properties').doc(propertyId).update({
        'status': 'closed',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      debugPrint('✅ Property deleted (closed): $propertyId');
    } catch (e) {
      debugPrint('❌ Error deleting property: $e');
      rethrow;
    }
  }

  /// Increment view count
  Future<void> incrementViews(String propertyId) async {
    try {
      await _firestore.collection('properties').doc(propertyId).update({
        'viewCount': FieldValue.increment(1),
      });
    } catch (e) {
      debugPrint('⚠️ Error incrementing views: $e');
      // Don't throw - this is not critical
    }
  }

  /// Convert Listing to Firestore document
  Map<String, dynamic> _listingToFirestore(Listing listing) {
    return {
      'title': listing.title,
      'titleEn': listing.titleEn,
      'description': listing.description,
      'price': listing.price,
      'rentPrice': listing.rentPrice,
      'type': listing.type.value,
      'propertyType': listing.propertyType.value,
      'status': listing.status.value,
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
      'verified': listing.verified,
      'featured': listing.featured,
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
}
