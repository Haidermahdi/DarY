import 'package:cloud_firestore/cloud_firestore.dart';

/// 🏗️ Compound Status
enum CompoundStatus {
  underConstruction,
  completed;

  String get displayNameAr {
    switch (this) {
      case CompoundStatus.underConstruction:
        return 'قيد الإنشاء';
      case CompoundStatus.completed:
        return 'مكتمل';
    }
  }

  String get displayNameEn {
    switch (this) {
      case CompoundStatus.underConstruction:
        return 'Under Construction';
      case CompoundStatus.completed:
        return 'Completed';
    }
  }

  static CompoundStatus fromString(String? value) {
    switch (value) {
      case 'completed':
        return CompoundStatus.completed;
      case 'underConstruction':
      case 'under_construction':
        return CompoundStatus.underConstruction;
      default:
        return CompoundStatus.underConstruction;
    }
  }

  String get firestoreValue {
    switch (this) {
      case CompoundStatus.underConstruction:
        return 'under_construction';
      case CompoundStatus.completed:
        return 'completed';
    }
  }
}

/// 🏙️ Compound Model
class Compound {
  final String id;
  final String nameAr;
  final String nameEn;
  final String companyId;
  final String? city;
  final String? areaName;
  final GeoPoint? location;
  final String? coverImage;
  final List<String> gallery;
  final List<String> amenities;
  final DateTime? deliveryDate;
  final CompoundStatus status;
  final String? description;
  final num? startingPrice;
  final String? currency;
  final num? minArea;
  final num? maxArea;
  final int? minBedrooms;
  final int? maxBedrooms;
  final int? minBathrooms;
  final int? maxBathrooms;
  final List<Map<String, dynamic>> units;
  final List<Map<String, dynamic>> paymentPlans;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Compound({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.companyId,
    this.city,
    this.areaName,
    this.location,
    this.coverImage,
    this.gallery = const [],
    this.amenities = const [],
    this.deliveryDate,
    this.status = CompoundStatus.underConstruction,
    this.description,
    this.startingPrice,
    this.currency,
    this.minArea,
    this.maxArea,
    this.minBedrooms,
    this.maxBedrooms,
    this.minBathrooms,
    this.maxBathrooms,
    this.units = const [],
    this.paymentPlans = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory Compound.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Compound.fromJson(data, doc.id);
  }

  factory Compound.fromJson(Map<String, dynamic> json, [String? id]) {
    return Compound(
      id: id ?? json['id'] as String? ?? '',
      nameAr: json['name_ar'] as String? ?? json['name'] as String? ?? '',
      nameEn: json['name_en'] as String? ?? json['name'] as String? ?? '',
      companyId: json['company_id'] as String? ?? '',
      city: json['city'] as String?,
      areaName: json['area_name'] as String?,
      location: json['location'] as GeoPoint?,
      coverImage: json['cover_image'] as String?,
      gallery: (json['gallery'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      amenities: (json['amenities'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      deliveryDate: _parseTimestamp(json['delivery_date']),
      status: CompoundStatus.fromString(json['status'] as String?),
      description: json['description'] as String?,
      startingPrice: json['starting_price'] as num?,
      currency: json['currency'] as String?,
      minArea: json['min_area'] as num?,
      maxArea: json['max_area'] as num?,
      minBedrooms: json['min_bedrooms'] as int?,
      maxBedrooms: json['max_bedrooms'] as int?,
      minBathrooms: json['min_bathrooms'] as int?,
      maxBathrooms: json['max_bathrooms'] as int?,
      units: (json['units'] as List<dynamic>?)?.map((e) => e as Map<String, dynamic>).toList() ?? const [],
      paymentPlans: (json['payment_plans'] as List<dynamic>?)?.map((e) => e as Map<String, dynamic>).toList() ?? const [],
      createdAt: _parseTimestamp(json['created_at']),
      updatedAt: _parseTimestamp(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_ar': nameAr,
      'name_en': nameEn,
      'company_id': companyId,
      if (city != null) 'city': city,
      if (areaName != null) 'area_name': areaName,
      if (location != null) 'location': location,
      if (coverImage != null) 'cover_image': coverImage,
      'gallery': gallery,
      'amenities': amenities,
      if (deliveryDate != null) 'delivery_date': deliveryDate!.millisecondsSinceEpoch,
      'status': status.firestoreValue,
      if (description != null) 'description': description,
      if (startingPrice != null) 'starting_price': startingPrice,
      if (currency != null) 'currency': currency,
      if (minArea != null) 'min_area': minArea,
      if (maxArea != null) 'max_area': maxArea,
      if (minBedrooms != null) 'min_bedrooms': minBedrooms,
      if (maxBedrooms != null) 'max_bedrooms': maxBedrooms,
      if (minBathrooms != null) 'min_bathrooms': minBathrooms,
      if (maxBathrooms != null) 'max_bathrooms': maxBathrooms,
      if (createdAt != null) 'created_at': createdAt!.millisecondsSinceEpoch,
      if (updatedAt != null) 'updated_at': updatedAt!.millisecondsSinceEpoch,
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name_ar': nameAr,
      'name_en': nameEn,
      'company_id': companyId,
      if (city != null) 'city': city,
      if (areaName != null) 'area_name': areaName,
      if (location != null) 'location': location,
      if (coverImage != null) 'cover_image': coverImage,
      'gallery': gallery,
      'amenities': amenities,
      if (deliveryDate != null) 'delivery_date': Timestamp.fromDate(deliveryDate!),
      'status': status.firestoreValue,
      if (description != null) 'description': description,
      if (startingPrice != null) 'starting_price': startingPrice,
      if (currency != null) 'currency': currency,
      if (minArea != null) 'min_area': minArea,
      if (maxArea != null) 'max_area': maxArea,
      if (minBedrooms != null) 'min_bedrooms': minBedrooms,
      if (maxBedrooms != null) 'max_bedrooms': maxBedrooms,
      if (minBathrooms != null) 'min_bathrooms': minBathrooms,
      if (maxBathrooms != null) 'max_bathrooms': maxBathrooms,
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    };
  }

  Compound copyWith({
    String? id,
    String? nameAr,
    String? nameEn,
    String? companyId,
    String? city,
    String? areaName,
    GeoPoint? location,
    String? coverImage,
    List<String>? gallery,
    List<String>? amenities,
    DateTime? deliveryDate,
    CompoundStatus? status,
    String? description,
    num? startingPrice,
    String? currency,
    num? minArea,
    num? maxArea,
    int? minBedrooms,
    int? maxBedrooms,
    int? minBathrooms,
    int? maxBathrooms,
    List<Map<String, dynamic>>? units,
    List<Map<String, dynamic>>? paymentPlans,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Compound(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      companyId: companyId ?? this.companyId,
      city: city ?? this.city,
      areaName: areaName ?? this.areaName,
      location: location ?? this.location,
      coverImage: coverImage ?? this.coverImage,
      gallery: gallery ?? this.gallery,
      amenities: amenities ?? this.amenities,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      status: status ?? this.status,
      description: description ?? this.description,
      startingPrice: startingPrice ?? this.startingPrice,
      currency: currency ?? this.currency,
      minArea: minArea ?? this.minArea,
      maxArea: maxArea ?? this.maxArea,
      minBedrooms: minBedrooms ?? this.minBedrooms,
      maxBedrooms: maxBedrooms ?? this.maxBedrooms,
      minBathrooms: minBathrooms ?? this.minBathrooms,
      maxBathrooms: maxBathrooms ?? this.maxBathrooms,
      units: units ?? this.units,
      paymentPlans: paymentPlans ?? this.paymentPlans,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// 🏘️ Compound Unit Types
enum CompoundUnitType {
  apartment,
  villa,
  townhouse;

  static CompoundUnitType fromString(String? value) {
    switch (value) {
      case 'villa':
        return CompoundUnitType.villa;
      case 'townhouse':
        return CompoundUnitType.townhouse;
      case 'apartment':
      default:
        return CompoundUnitType.apartment;
    }
  }

  String get firestoreValue {
    switch (this) {
      case CompoundUnitType.apartment:
        return 'apartment';
      case CompoundUnitType.villa:
        return 'villa';
      case CompoundUnitType.townhouse:
        return 'townhouse';
    }
  }
}

/// 🏘️ Compound Unit Model
class CompoundUnit {
  final String id;
  final String compoundId;
  final CompoundUnitType type;
  final String? category;
  final num area;
  final String areaUnit;
  final int bedrooms;
  final int bathrooms;
  final num price;
  final String currency;
  final String status; // available | reserved | sold
  final dynamic floor; // يمكن أن يكون int أو String
  final bool hasParking;
  final List<String> images;
  final String? finishing;
  final String? notes;
  final String? description;
  final List<String> features;

  const CompoundUnit({
    required this.id,
    required this.compoundId,
    required this.type,
    this.category,
    required this.area,
    this.areaUnit = 'm2',
    required this.bedrooms,
    required this.bathrooms,
    required this.price,
    required this.currency,
    this.status = 'available',
    this.floor,
    this.hasParking = false,
    this.images = const [],
    this.finishing,
    this.notes,
    this.description,
    this.features = const [],
  });

  factory CompoundUnit.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CompoundUnit.fromJson(data, doc.id);
  }

  factory CompoundUnit.fromJson(Map<String, dynamic> json, [String? id]) {
    return CompoundUnit(
      id: id ?? json['id'] as String? ?? '',
      compoundId: json['compound_id'] as String? ?? json['compoundId'] as String? ?? '',
      type: CompoundUnitType.fromString(json['type'] as String?),
      category: json['category'] as String?,
      area: json['area'] as num? ?? 0,
      areaUnit: json['area_unit'] as String? ?? 'm2',
      bedrooms: json['bedrooms'] as int? ?? 0,
      bathrooms: json['bathrooms'] as int? ?? 0,
      price: json['price'] as num? ?? 0,
      currency: json['currency'] as String? ?? 'IQD',
      status: json['status'] as String? ?? 'available',
      floor: json['floor'], // يمكن أن يكون int أو String
      hasParking: json['has_parking'] as bool? ?? false,
      images: (json['images'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      finishing: json['finishing'] as String?,
      notes: json['notes'] as String?,
      description: json['description'] as String?,
      features: (json['features'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'compound_id': compoundId,
      'type': type.firestoreValue,
      'area': area,
      'area_unit': areaUnit,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'price': price,
      'currency': currency,
      'status': status,
      if (floor != null) 'floor': floor,
      'has_parking': hasParking,
      'images': images,
      if (finishing != null) 'finishing': finishing,
      if (notes != null) 'notes': notes,
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'compound_id': compoundId,
      'type': type.firestoreValue,
      'area': area,
      'area_unit': areaUnit,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'price': price,
      'currency': currency,
      'status': status,
      if (floor != null) 'floor': floor,
      'has_parking': hasParking,
      'images': images,
      if (finishing != null) 'finishing': finishing,
      if (notes != null) 'notes': notes,
    };
  }
}

/// 💳 Payment Plan Model
class CompoundPaymentPlan {
  final String id;
  final String compoundId;
  final String? name;
  final num? downPaymentPercent;
  final num? monthlyInstallment;
  final int? numberOfMonths;
  final num? deliveryPaymentPercent;
  final String? bankPartner;
  final num? cashDiscountPercent;
  final String? notes;
  final String? description;

  const CompoundPaymentPlan({
    required this.id,
    required this.compoundId,
    this.name,
    this.downPaymentPercent,
    this.monthlyInstallment,
    this.numberOfMonths,
    this.deliveryPaymentPercent,
    this.bankPartner,
    this.cashDiscountPercent,
    this.notes,
    this.description,
  });

  factory CompoundPaymentPlan.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CompoundPaymentPlan.fromJson(data, doc.id);
  }

  factory CompoundPaymentPlan.fromJson(Map<String, dynamic> json, [String? id]) {
    return CompoundPaymentPlan(
      id: id ?? json['id'] as String? ?? '',
      compoundId: json['compound_id'] as String? ?? json['compoundId'] as String? ?? '',
      name: json['name'] as String?,
      downPaymentPercent: json['down_payment_percent'] as num? ?? json['down_payment'] as num?,
      monthlyInstallment: json['monthly_installment'] as num?,
      numberOfMonths: json['number_of_months'] as int? ?? json['installments'] as int?,
      deliveryPaymentPercent: json['delivery_payment_percent'] as num?,
      bankPartner: json['bank_partner'] as String?,
      cashDiscountPercent: json['cash_discount_percent'] as num?,
      notes: json['notes'] as String?,
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'compound_id': compoundId,
      if (downPaymentPercent != null) 'down_payment_percent': downPaymentPercent,
      if (monthlyInstallment != null) 'monthly_installment': monthlyInstallment,
      if (numberOfMonths != null) 'number_of_months': numberOfMonths,
      if (deliveryPaymentPercent != null) 'delivery_payment_percent': deliveryPaymentPercent,
      if (bankPartner != null) 'bank_partner': bankPartner,
      if (cashDiscountPercent != null) 'cash_discount_percent': cashDiscountPercent,
      if (notes != null) 'notes': notes,
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'compound_id': compoundId,
      if (downPaymentPercent != null) 'down_payment_percent': downPaymentPercent,
      if (monthlyInstallment != null) 'monthly_installment': monthlyInstallment,
      if (numberOfMonths != null) 'number_of_months': numberOfMonths,
      if (deliveryPaymentPercent != null) 'delivery_payment_percent': deliveryPaymentPercent,
      if (bankPartner != null) 'bank_partner': bankPartner,
      if (cashDiscountPercent != null) 'cash_discount_percent': cashDiscountPercent,
      if (notes != null) 'notes': notes,
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    };
  }
}

DateTime? _parseTimestamp(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is int) {
    // assume seconds
    return DateTime.fromMillisecondsSinceEpoch(value * 1000);
  }
  if (value is String) {
    return DateTime.tryParse(value);
  }
  return null;
}
