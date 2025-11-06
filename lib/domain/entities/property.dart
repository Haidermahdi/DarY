import 'package:equatable/equatable.dart';
import '../../models/listing.dart';

/// 🏠 Property Entity
/// Domain layer entity for properties

class Property extends Equatable {
  final String id;
  final String title;
  final String description;
  final double price;
  final double? rentPrice;
  final String type;
  final String forType; // 'sale' or 'rent'
  final String region;
  final String? neighborhood;
  final double latitude;
  final double longitude;
  final List<String> images;
  final int bedrooms;
  final int bathrooms;
  final double areaSize;
  final String ownerId;
  final String ownerName;
  final String ownerPhone;
  final bool isFeatured;
  final bool isNew;
  final bool isVerified;
  final DateTime createdAt;
  final DateTime? updatedAt;
  
  // Additional features
  final bool hasParking;
  final bool hasAC;
  final bool hasGarden;
  final bool hasPool;
  final bool hasElevator;
  final bool hasSecurity;
  final int? buildYear;
  final String? furnishing; // 'furnished' | 'semi-furnished' | 'unfurnished'
  
  const Property({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.rentPrice,
    required this.type,
    required this.forType,
    required this.region,
    this.neighborhood,
    required this.latitude,
    required this.longitude,
    required this.images,
    required this.bedrooms,
    required this.bathrooms,
    required this.areaSize,
    required this.ownerId,
    required this.ownerName,
    required this.ownerPhone,
    this.isFeatured = false,
    this.isNew = false,
    this.isVerified = false,
    required this.createdAt,
    this.updatedAt,
    this.hasParking = false,
    this.hasAC = false,
    this.hasGarden = false,
    this.hasPool = false,
    this.hasElevator = false,
    this.hasSecurity = false,
    this.buildYear,
    this.furnishing,
  });
  
  // Convert from Listing model
  factory Property.fromListing(Listing listing) {
    return Property(
      id: listing.id,
      title: listing.title,
      description: listing.description,
      price: listing.price,
      rentPrice: listing.rentPrice,
      type: listing.type.name,
      forType: listing.forType.name,
      region: listing.region,
      neighborhood: listing.neighborhood,
      latitude: listing.latitude,
      longitude: listing.longitude,
      images: listing.images,
      bedrooms: listing.bedrooms ?? 0,
      bathrooms: listing.bathrooms ?? 0,
      areaSize: listing.areaSize ?? 0,
      ownerId: listing.ownerId,
      ownerName: listing.ownerName,
      ownerPhone: listing.ownerPhone,
      isFeatured: listing.isFeatured,
      isNew: listing.isNew,
      isVerified: listing.isVerified,
      createdAt: listing.createdAt,
      updatedAt: listing.updatedAt,
      hasParking: listing.hasParking ?? false,
      hasAC: listing.hasAC ?? false,
      hasGarden: listing.hasGarden ?? false,
      hasPool: listing.hasPool ?? false,
      hasElevator: listing.hasElevator ?? false,
      hasSecurity: listing.hasSecurity ?? false,
      buildYear: listing.yearBuilt,
      furnishing: listing.furnishing,
    );
  }
  
  // Convert to Listing model
  Listing toListing() {
    return Listing(
      id: id,
      title: title,
      description: description,
      price: price,
      rentPrice: rentPrice,
      type: PropertyType.values.firstWhere((e) => e.name == type),
      forType: ForType.values.firstWhere((e) => e.name == forType),
      region: region,
      neighborhood: neighborhood,
      latitude: latitude,
      longitude: longitude,
      images: images,
      bedrooms: bedrooms,
      bathrooms: bathrooms,
      areaSize: areaSize,
      ownerId: ownerId,
      ownerName: ownerName,
      ownerPhone: ownerPhone,
      isFeatured: isFeatured,
      isNew: isNew,
      isVerified: isVerified,
      createdAt: createdAt,
      updatedAt: updatedAt,
      hasParking: hasParking,
      hasAC: hasAC,
      hasGarden: hasGarden,
      hasPool: hasPool,
      hasElevator: hasElevator,
      hasSecurity: hasSecurity,
      furnishing: furnishing,
    );
  }
  
  @override
  List<Object?> get props => [
        id,
        title,
        description,
        price,
        rentPrice,
        type,
        forType,
        region,
        neighborhood,
        latitude,
        longitude,
        images,
        bedrooms,
        bathrooms,
        areaSize,
        ownerId,
        ownerName,
        ownerPhone,
        isFeatured,
        isNew,
        isVerified,
        createdAt,
        updatedAt,
        hasParking,
        hasAC,
        hasGarden,
        hasPool,
        hasElevator,
        hasSecurity,
        buildYear,
        furnishing,
      ];
}

