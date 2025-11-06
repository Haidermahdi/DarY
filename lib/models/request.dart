import 'package:cloud_firestore/cloud_firestore.dart';
import 'listing.dart';

enum RequestIntent { rent, buy }

extension RequestIntentExtension on RequestIntent {
  String get value {
    switch (this) {
      case RequestIntent.rent:
        return 'rent';
      case RequestIntent.buy:
        return 'buy';
    }
  }

  static RequestIntent fromString(String value) {
    switch (value) {
      case 'rent':
        return RequestIntent.rent;
      case 'buy':
        return RequestIntent.buy;
      default:
        return RequestIntent.rent;
    }
  }
}

enum RequestStatus { open, closed }

extension RequestStatusExtension on RequestStatus {
  String get value {
    switch (this) {
      case RequestStatus.open:
        return 'open';
      case RequestStatus.closed:
        return 'closed';
    }
  }

  static RequestStatus fromString(String value) {
    switch (value) {
      case 'open':
        return RequestStatus.open;
      case 'closed':
        return RequestStatus.closed;
      default:
        return RequestStatus.open;
    }
  }
}

class Request {
  final String id;
  final String userId;
  final RequestIntent intent;
  final PropertyType? propertyType;
  final String city;
  final String? area;
  final double? budgetMin;
  final double? budgetMax;
  final int? bedroomsMin;
  final String? note;
  final RequestStatus status;
  final DateTime createdAt;

  Request({
    required this.id,
    required this.userId,
    required this.intent,
    this.propertyType,
    required this.city,
    this.area,
    this.budgetMin,
    this.budgetMax,
    this.bedroomsMin,
    this.note,
    this.status = RequestStatus.open,
    required this.createdAt,
  });

  factory Request.fromJson(Map<String, dynamic> json) {
    return Request(
      id: json['id'] as String,
      userId: json['userId'] as String,
      intent: RequestIntentExtension.fromString(
          json['intent'] as String? ?? 'rent'),
      propertyType: json['propertyType'] != null
          ? PropertyTypeExtension.fromString(json['propertyType'] as String)
          : null,
      city: json['city'] as String,
      area: json['area'] as String?,
      budgetMin: json['budgetMin'] != null
          ? (json['budgetMin'] as num).toDouble()
          : null,
      budgetMax: json['budgetMax'] != null
          ? (json['budgetMax'] as num).toDouble()
          : null,
      bedroomsMin: json['bedroomsMin'] as int?,
      note: json['note'] as String?,
      status: RequestStatusExtension.fromString(
          json['status'] as String? ?? 'open'),
      createdAt: (json['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'intent': intent.value,
      'propertyType': propertyType?.value,
      'city': city,
      'area': area,
      'budgetMin': budgetMin,
      'budgetMax': budgetMax,
      'bedroomsMin': bedroomsMin,
      'note': note,
      'status': status.value,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Request copyWith({
    String? id,
    String? userId,
    RequestIntent? intent,
    PropertyType? propertyType,
    String? city,
    String? area,
    double? budgetMin,
    double? budgetMax,
    int? bedroomsMin,
    String? note,
    RequestStatus? status,
    DateTime? createdAt,
  }) {
    return Request(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      intent: intent ?? this.intent,
      propertyType: propertyType ?? this.propertyType,
      city: city ?? this.city,
      area: area ?? this.area,
      budgetMin: budgetMin ?? this.budgetMin,
      budgetMax: budgetMax ?? this.budgetMax,
      bedroomsMin: bedroomsMin ?? this.bedroomsMin,
      note: note ?? this.note,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

