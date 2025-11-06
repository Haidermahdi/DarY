import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/listing.dart';

/// 🔄 Property Repository with Pagination Support
/// Handles Firestore queries with pagination and caching

class PropertyRepository {
  final FirebaseFirestore _firestore;
  static const int _pageSize = 20; // Properties per page
  DocumentSnapshot? _lastDocument; // For pagination cursor

  PropertyRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Get paginated properties with filters
  /// Returns: (List<Listing>, hasMore, lastDocument)
  Future<(List<Listing>, bool, DocumentSnapshot?)> getPropertiesPaginated({
    int pageSize = _pageSize,
    DocumentSnapshot? startAfter,
    PropertyFilters? filters,
    String? sortBy,
    bool ascending = true,
  }) async {
    try {
      Query query = _firestore.collection('properties');

      // Apply filters
      if (filters != null) {
        if (filters.propertyType != null) {
          query = query.where('propertyType', isEqualTo: filters.propertyType!.name);
        }
        if (filters.status != null) {
          query = query.where('type', isEqualTo: filters.status);
        }
        if (filters.minPrice != null) {
          query = query.where('price', isGreaterThanOrEqualTo: filters.minPrice);
        }
        if (filters.maxPrice != null) {
          query = query.where('price', isLessThanOrEqualTo: filters.maxPrice);
        }
        if (filters.bedrooms != null) {
          query = query.where('bedrooms', isEqualTo: filters.bedrooms);
        }
        if (filters.bathrooms != null) {
          query = query.where('bathrooms', isEqualTo: filters.bathrooms);
        }
        if (filters.minArea != null) {
          query = query.where('areaSize', isGreaterThanOrEqualTo: filters.minArea);
        }
        if (filters.maxArea != null) {
          query = query.where('areaSize', isLessThanOrEqualTo: filters.maxArea);
        }
      }

      // Apply sorting
      switch (sortBy) {
        case 'price':
          query = query.orderBy('price', descending: !ascending);
          break;
        case 'createdAt':
          query = query.orderBy('createdAt', descending: !ascending);
          break;
        case 'areaSize':
          query = query.orderBy('areaSize', descending: !ascending);
          break;
        default:
          query = query.orderBy('createdAt', descending: true);
      }

      // Pagination cursor
      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      // Limit results
      query = query.limit(pageSize + 1); // Fetch one extra to check if there's more

      final snapshot = await query.get();
      final docs = snapshot.docs;

      // Check if there are more pages
      final hasMore = docs.length > pageSize;
      final listingsDocs = hasMore ? docs.sublist(0, pageSize) : docs;
      final lastDoc = listingsDocs.isNotEmpty ? listingsDocs.last : null;

      // Convert to Listing objects
      final listings = listingsDocs.map((doc) {
        try {
          return Listing.fromJson({
            ...doc.data() as Map<String, dynamic>,
            'id': doc.id,
          });
        } catch (e) {
          debugPrint('Error parsing listing ${doc.id}: $e');
          return null;
        }
      }).whereType<Listing>().toList();

      return (listings, hasMore, lastDoc);
    } catch (e) {
      debugPrint('Error fetching paginated properties: $e');
      return (<Listing>[], false, null);
    }
  }

  /// Reset pagination cursor
  void resetPagination() {
    _lastDocument = null;
  }

  /// Get all properties (for backward compatibility - uses pagination)
  Future<List<Listing>> getAllProperties() async {
    final (listings, _, _) = await getPropertiesPaginated();
    return listings;
  }

  /// Get property by ID
  Future<Listing?> getPropertyById(String id) async {
    try {
      final doc = await _firestore.collection('properties').doc(id).get();
      if (!doc.exists) return null;

      return Listing.fromJson({
        ...doc.data()!,
        'id': doc.id,
      });
    } catch (e) {
      debugPrint('Error fetching property $id: $e');
      return null;
    }
  }
}

/// 🔍 Property Filters
class PropertyFilters {
  final PropertyType? propertyType;
  final String? status; // 'sale' or 'rent'
  final double? minPrice;
  final double? maxPrice;
  final int? bedrooms;
  final int? bathrooms;
  final double? minArea;
  final double? maxArea;
  final String? region;
  final bool? hasPhotos;

  PropertyFilters({
    this.propertyType,
    this.status,
    this.minPrice,
    this.maxPrice,
    this.bedrooms,
    this.bathrooms,
    this.minArea,
    this.maxArea,
    this.region,
    this.hasPhotos,
  });

  bool get hasActiveFilters {
    return propertyType != null ||
        status != null ||
        minPrice != null ||
        maxPrice != null ||
        bedrooms != null ||
        bathrooms != null ||
        minArea != null ||
        maxArea != null ||
        region != null ||
        hasPhotos != null;
  }

  PropertyFilters copyWith({
    PropertyType? propertyType,
    String? status,
    double? minPrice,
    double? maxPrice,
    int? bedrooms,
    int? bathrooms,
    double? minArea,
    double? maxArea,
    String? region,
    bool? hasPhotos,
  }) {
    return PropertyFilters(
      propertyType: propertyType ?? this.propertyType,
      status: status ?? this.status,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      minArea: minArea ?? this.minArea,
      maxArea: maxArea ?? this.maxArea,
      region: region ?? this.region,
      hasPhotos: hasPhotos ?? this.hasPhotos,
    );
  }
}

