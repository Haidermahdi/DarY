import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../models/listing.dart';
import '../../models/compound.dart';

/// Top-level functions for compute isolates
/// These functions must be top-level and cannot be closures

/// Parse listings from JSON string
List<Listing> parseListings(String jsonString) {
  try {
    final jsonData = json.decode(jsonString);
    final jsonList = jsonData is List ? jsonData : (jsonData['properties'] as List? ?? []);
    return jsonList.map((json) => Listing.fromJson(json)).toList();
  } catch (e) {
    debugPrint('❌ Error parsing listings: $e');
    return [];
  }
}

/// Parse compounds from JSON string
List<Compound> parseCompounds(String jsonString) {
  try {
    final Map<String, dynamic> jsonMap = json.decode(jsonString) as Map<String, dynamic>;
    final List<dynamic> compoundsJson = jsonMap['compounds'] as List<dynamic>? ?? [];
    return compoundsJson.map((json) {
      return Compound.fromJson(json, json['id'] as String?);
    }).toList();
  } catch (e) {
    debugPrint('❌ Error parsing compounds: $e');
    return [];
  }
}

/// Filter listings (heavy operation moved to isolate)
/// Takes a Map with filter parameters
List<Listing> filterListings(Map<String, dynamic> params) {
  final listings = params['listings'] as List<Listing>;
  final type = params['type'] as ListingType?;
  final propertyType = params['propertyType'] as PropertyType?;
  final minPrice = params['minPrice'] as double?;
  final maxPrice = params['maxPrice'] as double?;
  final minBedrooms = params['minBedrooms'] as int?;
  final minBathrooms = params['minBathrooms'] as int?;
  final minArea = params['minArea'] as double?;
  final maxArea = params['maxArea'] as double?;
  final city = params['city'] as String?;
  final area = params['area'] as String?;

  return listings.where((p) {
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

/// Filter compounds (heavy operation moved to isolate)
List<Compound> filterCompounds({
  required List<Compound> compounds,
  String? city,
  int? maxBedrooms,
  num? maxPrice,
  String? status,
}) {
  var filtered = compounds;
  
  if (city != null && city.isNotEmpty) {
    filtered = filtered.where((c) => c.city == city).toList();
  }
  if (maxBedrooms != null) {
    filtered = filtered.where((c) => (c.minBedrooms ?? 0) <= maxBedrooms).toList();
  }
  if (maxPrice != null) {
    filtered = filtered.where((c) => (c.startingPrice ?? 0) <= maxPrice).toList();
  }
  if (status != null) {
    filtered = filtered.where((c) => c.status.toString() == status).toList();
  }
  
  return filtered;
}

