import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/listing.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../repositories/auth_repo.dart';

class ListingsFilters {
  final String? city;
  final String? area;
  final ListingType? type;
  final PropertyType? propertyType;
  final double? priceMin;
  final double? priceMax;
  final int? bedrooms;
  final int? bathrooms;
  final double? areaSizeMin;
  final double? areaSizeMax;
  final bool? furnished;
  final bool? featured;
  final bool? verified;
  final bool? hasImages;
  final bool? hasVideos;
  final String? searchQuery;
  final SortOrder? sortBy;
  final double? nearLatitude;
  final double? nearLongitude;

  ListingsFilters({
    this.city,
    this.area,
    this.type,
    this.propertyType,
    this.priceMin,
    this.priceMax,
    this.bedrooms,
    this.bathrooms,
    this.areaSizeMin,
    this.areaSizeMax,
    this.furnished,
    this.featured,
    this.verified,
    this.hasImages,
    this.hasVideos,
    this.searchQuery,
    this.sortBy,
    this.nearLatitude,
    this.nearLongitude,
  });

  ListingsFilters copyWith({
    String? city,
    String? area,
    ListingType? type,
    PropertyType? propertyType,
    double? priceMin,
    double? priceMax,
    int? bedrooms,
    int? bathrooms,
    double? areaSizeMin,
    double? areaSizeMax,
    bool? furnished,
    bool? featured,
    bool? verified,
    bool? hasImages,
    bool? hasVideos,
    String? searchQuery,
    SortOrder? sortBy,
    double? nearLatitude,
    double? nearLongitude,
  }) {
    return ListingsFilters(
      city: city ?? this.city,
      area: area ?? this.area,
      type: type ?? this.type,
      propertyType: propertyType ?? this.propertyType,
      priceMin: priceMin ?? this.priceMin,
      priceMax: priceMax ?? this.priceMax,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      areaSizeMin: areaSizeMin ?? this.areaSizeMin,
      areaSizeMax: areaSizeMax ?? this.areaSizeMax,
      furnished: furnished ?? this.furnished,
      featured: featured ?? this.featured,
      verified: verified ?? this.verified,
      hasImages: hasImages ?? this.hasImages,
      hasVideos: hasVideos ?? this.hasVideos,
      searchQuery: searchQuery ?? this.searchQuery,
      sortBy: sortBy ?? this.sortBy,
      nearLatitude: nearLatitude ?? this.nearLatitude,
      nearLongitude: nearLongitude ?? this.nearLongitude,
    );
  }
}

enum SortOrder {
  newest,
  oldest,
  priceLowToHigh,
  priceHighToLow,
  nearest,
  mostViewed,
}

class ListingsRepo {
  final FirestoreService _firestoreService;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  ListingsRepo(this._firestoreService);

  Stream<List<Listing>> fetch({int page = 0, ListingsFilters? filters, DocumentSnapshot? lastDoc}) {
    Query query = _firestore.collection('properties'); // Use 'properties' not 'listings'

    if (filters != null) {
      if (filters.city != null) {
        query = query.where('city', isEqualTo: filters.city);
      }
      if (filters.type != null) {
        query = query.where('type', isEqualTo: filters.type!.value);
      }
      if (filters.propertyType != null) {
        query = query.where('propertyType',
            isEqualTo: filters.propertyType!.value);
      }
      if (filters.priceMin != null) {
        query = query.where('price', isGreaterThanOrEqualTo: filters.priceMin);
      }
      if (filters.priceMax != null) {
        query = query.where('price', isLessThanOrEqualTo: filters.priceMax);
      }
      if (filters.bedrooms != null) {
        query = query.where('bedrooms', isGreaterThanOrEqualTo: filters.bedrooms);
      }
    }

    query = query
        .where('status', isEqualTo: 'active')
        .orderBy('createdAt', descending: true);

    if (lastDoc != null && page > 0) {
      query = query.startAfterDocument(lastDoc);
    }

    query = query.limit(10);

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Listing.fromJson({...data, 'id': doc.id});
      }).toList();
    });
  }

  Stream<List<Listing>> myListingsStream(String ownerId) {
    return _firestore
        .collection('properties') // Use 'properties' not 'listings'
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Listing.fromJson({...data, 'id': doc.id});
      }).toList();
    });
  }

  Future<Listing?> getById(String id) async {
    final doc = await _firestore.collection('properties').doc(id).get(); // Use 'properties'
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      return Listing.fromJson({...data, 'id': doc.id});
    }
    return null;
  }

  Future<void> create(Listing listing, {List<File>? images}) async {
    List<String> imageUrls = [];
    
    if (images != null && images.isNotEmpty) {
      final storageService = FirebaseStorageService();
      imageUrls = await storageService.uploadPropertyImages(
        propertyId: listing.id,
        imageFiles: images,
      );
    }

    final listingData = listing.copyWith(images: imageUrls).toJson();
    listingData['createdAt'] = FieldValue.serverTimestamp();
    listingData['updatedAt'] = FieldValue.serverTimestamp();
    
    await _firestore.collection('properties').doc(listing.id).set(listingData);
  }

  Future<void> update(String listingId, Map<String, dynamic> data) async {
    data['updatedAt'] = FieldValue.serverTimestamp();
    await _firestore.collection('properties').doc(listingId).update(data); // Use 'properties'
  }

  Future<void> toggleStatus(String listingId, ListingStatus status) async {
    await _firestore
        .collection('properties') // Use 'properties'
        .doc(listingId)
        .update({'status': status.value});
  }

  Future<void> delete(String listingId) async {
    await _firestore.collection('properties').doc(listingId).delete(); // Use 'properties'
  }
}

final listingsRepoProvider = Provider<ListingsRepo>((ref) {
  return ListingsRepo(ref.watch(firestoreServiceProvider));
});

