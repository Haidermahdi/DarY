import 'package:flutter/foundation.dart';
import '../data/agency_repository.dart';
import '../models/agency.dart';

/// 🏢 Agency Service
/// Business logic for agencies/agents
class AgencyService {
  final AgencyRepository _repository;

  AgencyService({AgencyRepository? repository})
      : _repository = repository ?? AgencyRepository();

  /// Get agencies with filters
  Future<List<Agency>> getAgencies({
    String? query,
    String? city,
    AgencyType? type,
    bool? verified,
    int limit = 20,
  }) async {
    return _repository.getAgencies(
      query: query,
      city: city,
      type: type,
      verified: verified,
      limit: limit,
    );
  }

  /// Search agencies
  Future<List<Agency>> searchAgencies(String query, {int limit = 20}) async {
    return _repository.searchAgencies(query, limit: limit);
  }

  /// Get agency by ID
  Future<Agency?> getAgency(String id) async {
    return _repository.getAgency(id);
  }

  /// Stream agency
  Stream<Agency?> streamAgency(String id) {
    return _repository.streamAgency(id);
  }

  /// Get agencies by city
  Future<List<Agency>> getAgenciesByCity(String city) async {
    return _repository.getAgenciesByCity(city);
  }

  /// Get verified agencies
  Future<List<Agency>> getVerifiedAgencies() async {
    return _repository.getVerifiedAgencies();
  }

  /// Get top agencies
  Future<List<Agency>> getTopAgencies({int limit = 10}) async {
    return _repository.getTopAgencies(limit: limit);
  }

  /// Get available cities
  Future<List<String>> getCities() async {
    return _repository.getCities();
  }

  /// Get statistics
  Future<AgencyStatistics> getStatistics() async {
    try {
      final totalCount = await _repository.countAgencies();
      final verified = await _repository.getVerifiedAgencies();
      final topAgencies = await _repository.getTopAgencies(limit: 5);
      
      return AgencyStatistics(
        totalAgencies: totalCount,
        verifiedAgencies: verified.length,
        topAgencies: topAgencies,
      );
    } catch (e) {
      debugPrint('❌ Error getting statistics: $e');
      return AgencyStatistics(
        totalAgencies: 0,
        verifiedAgencies: 0,
        topAgencies: [],
      );
    }
  }

  /// Format phone for WhatsApp
  String formatWhatsAppUrl(String phone) {
    // Remove special characters and spaces
    final cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');
    return 'https://wa.me/$cleaned';
  }

  /// Format phone for call
  String formatCallUrl(String phone) {
    return 'tel:$phone';
  }

  /// Validate agency data
  bool validateAgency(Agency agency) {
    if (agency.nameAr.isEmpty || agency.nameEn.isEmpty) return false;
    if (agency.city.isEmpty) return false;
    if (agency.phones.isEmpty) return false;
    if (agency.logoUrl.isEmpty) return false;
    return true;
  }
}

/// Agency Statistics
class AgencyStatistics {
  final int totalAgencies;
  final int verifiedAgencies;
  final List<Agency> topAgencies;

  AgencyStatistics({
    required this.totalAgencies,
    required this.verifiedAgencies,
    required this.topAgencies,
  });
}

