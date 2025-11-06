import 'package:cloud_firestore/cloud_firestore.dart';

enum ListingType { rent, sale }

extension ListingTypeExtension on ListingType {
  String get value {
    switch (this) {
      case ListingType.rent:
        return 'rent';
      case ListingType.sale:
        return 'sale';
    }
  }

  String get displayName {
    switch (this) {
      case ListingType.rent:
        return 'للإيجار';
      case ListingType.sale:
        return 'للبيع';
    }
  }

  static ListingType fromString(String value) {
    switch (value) {
      case 'rent':
        return ListingType.rent;
      case 'sale':
        return ListingType.sale;
      default:
        return ListingType.rent;
    }
  }
}

enum PropertyType { apartment, house, villa, land, shop, commercial, farm, investment }

enum ListingSource { manual, google }

extension PropertyTypeExtension on PropertyType {
  String get value {
    switch (this) {
      case PropertyType.apartment:
        return 'apartment';
      case PropertyType.house:
        return 'house';
      case PropertyType.villa:
        return 'villa';
      case PropertyType.land:
        return 'land';
      case PropertyType.shop:
        return 'shop';
      case PropertyType.commercial:
        return 'commercial';
      case PropertyType.farm:
        return 'farm';
      case PropertyType.investment:
        return 'investment';
    }
  }

  static PropertyType fromString(String value) {
    switch (value) {
      case 'apartment':
        return PropertyType.apartment;
      case 'house':
        return PropertyType.house;
      case 'villa':
        return PropertyType.villa;
      case 'land':
        return PropertyType.land;
      case 'shop':
        return PropertyType.shop;
      case 'commercial':
        return PropertyType.commercial;
      case 'farm':
        return PropertyType.farm;
      case 'investment':
        return PropertyType.investment;
      default:
        return PropertyType.apartment;
    }
  }
  
  String get displayName {
    switch (this) {
      case PropertyType.apartment:
        return 'شقة';
      case PropertyType.house:
        return 'بيت';
      case PropertyType.villa:
        return 'فيلا';
      case PropertyType.land:
        return 'أرض';
      case PropertyType.shop:
        return 'محل';
      case PropertyType.commercial:
        return 'تجاري';
      case PropertyType.farm:
        return 'مزرعة';
      case PropertyType.investment:
        return 'استثمار';
    }
  }
}

extension ListingSourceExtension on ListingSource {
  String get value {
    switch (this) {
      case ListingSource.manual:
        return 'manual';
      case ListingSource.google:
        return 'google';
    }
  }

  static ListingSource fromString(String value) {
    switch (value) {
      case 'google':
        return ListingSource.google;
      default:
        return ListingSource.manual;
    }
  }
}

enum ListingStatus { active, paused, closed }

extension ListingStatusExtension on ListingStatus {
  String get value {
    switch (this) {
      case ListingStatus.active:
        return 'active';
      case ListingStatus.paused:
        return 'paused';
      case ListingStatus.closed:
        return 'closed';
    }
  }

  static ListingStatus fromString(String value) {
    switch (value) {
      case 'active':
        return ListingStatus.active;
      case 'paused':
        return ListingStatus.paused;
      case 'closed':
        return ListingStatus.closed;
      default:
        return ListingStatus.active;
    }
  }
}

class Listing {
  final String id;
  final String ownerId;
  final ListingType type;
  final PropertyType propertyType;
  final String title;
  final String? titleEn;
  final String description;
  final String city;
  final String? area;
  final String? locationText;
  final double? latitude;
  final double? longitude;
  final double price;
  final int? bedrooms;
  final int? bathrooms;
  final double? areaSize;
  final bool furnished;
  final List<String> amenities;
  final List<String> images;
  final List<String>? videos;
  final ListingStatus status;
  final bool featured;
  final bool verified;
  final ListingSource source;
  final int viewCount;
  final String? buildYear;
  final bool hasParking;
  final bool hasAC;
  final bool hasGarden;
  final bool hasPool;
  final bool hasSecurity;
  final bool hasElevator;
  final bool hasBalcony;
  final double? rentPrice;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Getters for compatibility
  String get address => locationText ?? area ?? city;
  int? get yearBuilt => buildYear != null ? int.tryParse(buildYear!) : null;
  bool get isFurnished => furnished;

  Listing({
    required this.id,
    required this.ownerId,
    required this.type,
    required this.propertyType,
    required this.title,
    this.titleEn,
    required this.description,
    required this.city,
    this.area,
    this.locationText,
    this.latitude,
    this.longitude,
    required this.price,
    this.bedrooms,
    this.bathrooms,
    this.areaSize,
    this.furnished = false,
    this.amenities = const [],
    this.images = const [],
    this.videos,
    this.status = ListingStatus.active,
    this.featured = false,
    this.verified = false,
    this.source = ListingSource.manual,
    this.viewCount = 0,
    this.buildYear,
    this.hasParking = false,
    this.hasAC = false,
    this.hasGarden = false,
    this.hasPool = false,
    this.hasSecurity = false,
    this.hasElevator = false,
    this.hasBalcony = false,
    this.rentPrice,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Helper to parse DateTime from various formats (String or Timestamp)
  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.parse(value);
    if (value is DateTime) return value;
    return DateTime.now();
  }

  factory Listing.fromJson(Map<String, dynamic> json) {
    return Listing(
      id: json['id'] as String,
      ownerId: json['ownerId'] as String,
      type: ListingTypeExtension.fromString(json['type'] as String? ?? 'rent'),
      propertyType: PropertyTypeExtension.fromString(
          json['propertyType'] as String? ?? 'apartment'),
      title: json['title'] as String,
      titleEn: json['titleEn'] as String?,
      description: json['description'] as String,
      city: json['city'] as String,
      area: json['area'] as String?,
      locationText: json['locationText'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      price: (json['price'] as num).toDouble(),
      bedrooms: json['bedrooms'] as int?,
      bathrooms: json['bathrooms'] as int?,
      areaSize: (json['areaSize'] as num?)?.toDouble(),
      furnished: json['furnished'] as bool? ?? false,
      amenities: List<String>.from(json['amenities'] as List? ?? []),
      images: List<String>.from(json['images'] as List? ?? []),
      videos: json['videos'] != null ? List<String>.from(json['videos'] as List) : null,
      status: ListingStatusExtension.fromString(
          json['status'] as String? ?? 'active'),
      featured: json['featured'] as bool? ?? false,
      verified: json['verified'] as bool? ?? false,
      source: ListingSourceExtension.fromString(json['source'] as String? ?? 'manual'),
      viewCount: json['viewCount'] as int? ?? 0,
      buildYear: json['buildYear'] as String?,
      hasParking: json['hasParking'] as bool? ?? false,
      hasAC: json['hasAC'] as bool? ?? false,
      hasGarden: json['hasGarden'] as bool? ?? false,
      hasPool: json['hasPool'] as bool? ?? false,
      hasSecurity: json['hasSecurity'] as bool? ?? false,
      hasElevator: json['hasElevator'] as bool? ?? false,
      hasBalcony: json['hasBalcony'] as bool? ?? false,
      rentPrice: (json['rentPrice'] as num?)?.toDouble(),
      createdAt: _parseDateTime(json['createdAt']),
      updatedAt: _parseDateTime(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerId': ownerId,
      'type': type.value,
      'propertyType': propertyType.value,
      'title': title,
      'titleEn': titleEn,
      'description': description,
      'city': city,
      'area': area,
      'locationText': locationText,
      'latitude': latitude,
      'longitude': longitude,
      'price': price,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'areaSize': areaSize,
      'furnished': furnished,
      'amenities': amenities,
      'images': images,
      'videos': videos,
      'status': status.value,
      'featured': featured,
      'verified': verified,
      'source': source.value,
      'viewCount': viewCount,
      'buildYear': buildYear,
      'hasParking': hasParking,
      'hasAC': hasAC,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Listing copyWith({
    String? id,
    String? ownerId,
    ListingType? type,
    PropertyType? propertyType,
    String? title,
    String? titleEn,
    String? description,
    String? city,
    String? area,
    String? locationText,
    double? latitude,
    double? longitude,
    double? price,
    int? bedrooms,
    int? bathrooms,
    double? areaSize,
    bool? furnished,
    List<String>? amenities,
    List<String>? images,
    List<String>? videos,
    ListingStatus? status,
    bool? featured,
    bool? verified,
    ListingSource? source,
    int? viewCount,
    String? buildYear,
    bool? hasParking,
    bool? hasAC,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Listing(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      type: type ?? this.type,
      propertyType: propertyType ?? this.propertyType,
      title: title ?? this.title,
      titleEn: titleEn ?? this.titleEn,
      description: description ?? this.description,
      city: city ?? this.city,
      area: area ?? this.area,
      locationText: locationText ?? this.locationText,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      price: price ?? this.price,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      areaSize: areaSize ?? this.areaSize,
      furnished: furnished ?? this.furnished,
      amenities: amenities ?? this.amenities,
      images: images ?? this.images,
      videos: videos ?? this.videos,
      status: status ?? this.status,
      featured: featured ?? this.featured,
      verified: verified ?? this.verified,
      source: source ?? this.source,
      viewCount: viewCount ?? this.viewCount,
      buildYear: buildYear ?? this.buildYear,
      hasParking: hasParking ?? this.hasParking,
      hasAC: hasAC ?? this.hasAC,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

