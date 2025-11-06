import 'package:cloud_firestore/cloud_firestore.dart';

/// 🏢 Agency/Agent Type
enum AgencyType {
  agency,
  agent;

  String get displayNameAr {
    switch (this) {
      case AgencyType.agency:
        return 'شركة';
      case AgencyType.agent:
        return 'وسيط';
    }
  }

  String get displayNameEn {
    switch (this) {
      case AgencyType.agency:
        return 'Agency';
      case AgencyType.agent:
        return 'Agent';
    }
  }

  static AgencyType fromString(String value) {
    return AgencyType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AgencyType.agency,
    );
  }
}

/// 🏢 Branch Model
class Branch {
  final String city;
  final String address;
  final String phone;

  const Branch({
    required this.city,
    required this.address,
    required this.phone,
  });

  factory Branch.fromJson(Map<String, dynamic> json) {
    return Branch(
      city: json['city'] as String? ?? '',
      address: json['address'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'city': city,
      'address': address,
      'phone': phone,
    };
  }

  Branch copyWith({
    String? city,
    String? address,
    String? phone,
  }) {
    return Branch(
      city: city ?? this.city,
      address: address ?? this.address,
      phone: phone ?? this.phone,
    );
  }
}

/// 🏢 Agency Model
class Agency {
  final String id;
  final AgencyType type;
  final String nameAr;
  final String nameEn;
  final String logoUrl;
  final String? bannerUrl;
  final String city;
  final List<String> phones;
  final String? whatsapp;
  final String? email;
  final String? website;
  final List<Branch> branches;
  final int listingsCount;
  final double? rating;
  final bool verified;
  final List<String> keywords;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Agency({
    required this.id,
    required this.type,
    required this.nameAr,
    required this.nameEn,
    required this.logoUrl,
    this.bannerUrl,
    required this.city,
    required this.phones,
    this.whatsapp,
    this.email,
    this.website,
    required this.branches,
    this.listingsCount = 0,
    this.rating,
    this.verified = false,
    required this.keywords,
    required this.createdAt,
    this.updatedAt,
  });

  factory Agency.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Agency.fromJson(data, doc.id);
  }

  factory Agency.fromJson(Map<String, dynamic> json, [String? id]) {
    return Agency(
      id: id ?? json['id'] as String,
      type: AgencyType.fromString(json['type'] as String? ?? 'agency'),
      nameAr: json['name_ar'] as String? ?? '',
      nameEn: json['name_en'] as String? ?? '',
      logoUrl: json['logo_url'] as String? ?? '',
      bannerUrl: json['banner_url'] as String?,
      city: json['city'] as String? ?? '',
      phones: (json['phones'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      whatsapp: json['whatsapp'] as String?,
      email: json['email'] as String?,
      website: json['website'] as String?,
      branches: (json['branches'] as List<dynamic>?)
              ?.map((e) => Branch.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      listingsCount: json['listings_count'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble(),
      verified: json['verified'] as bool? ?? false,
      keywords: (json['keywords'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      createdAt: json['created_at'] is Timestamp
          ? (json['created_at'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch((json['created_at'] as int? ?? 0) * 1000),
      updatedAt: json['updated_at'] != null
          ? (json['updated_at'] is Timestamp
              ? (json['updated_at'] as Timestamp).toDate()
              : DateTime.fromMillisecondsSinceEpoch((json['updated_at'] as int) * 1000))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'name_ar': nameAr,
      'name_en': nameEn,
      'logo_url': logoUrl,
      if (bannerUrl != null) 'banner_url': bannerUrl,
      'city': city,
      'phones': phones,
      if (whatsapp != null) 'whatsapp': whatsapp,
      if (email != null) 'email': email,
      if (website != null) 'website': website,
      'branches': branches.map((b) => b.toJson()).toList(),
      'listings_count': listingsCount,
      if (rating != null) 'rating': rating,
      'verified': verified,
      'keywords': keywords,
      'created_at': createdAt.millisecondsSinceEpoch ~/ 1000,
      if (updatedAt != null) 'updated_at': updatedAt!.millisecondsSinceEpoch ~/ 1000,
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'type': type.name,
      'name_ar': nameAr,
      'name_en': nameEn,
      'logo_url': logoUrl,
      if (bannerUrl != null) 'banner_url': bannerUrl,
      'city': city,
      'phones': phones,
      if (whatsapp != null) 'whatsapp': whatsapp,
      if (email != null) 'email': email,
      if (website != null) 'website': website,
      'branches': branches.map((b) => b.toJson()).toList(),
      'listings_count': listingsCount,
      if (rating != null) 'rating': rating,
      'verified': verified,
      'keywords': keywords,
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    };
  }

  Agency copyWith({
    String? id,
    AgencyType? type,
    String? nameAr,
    String? nameEn,
    String? logoUrl,
    String? bannerUrl,
    String? city,
    List<String>? phones,
    String? whatsapp,
    String? email,
    String? website,
    List<Branch>? branches,
    int? listingsCount,
    double? rating,
    bool? verified,
    List<String>? keywords,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Agency(
      id: id ?? this.id,
      type: type ?? this.type,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      logoUrl: logoUrl ?? this.logoUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      city: city ?? this.city,
      phones: phones ?? this.phones,
      whatsapp: whatsapp ?? this.whatsapp,
      email: email ?? this.email,
      website: website ?? this.website,
      branches: branches ?? this.branches,
      listingsCount: listingsCount ?? this.listingsCount,
      rating: rating ?? this.rating,
      verified: verified ?? this.verified,
      keywords: keywords ?? this.keywords,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

