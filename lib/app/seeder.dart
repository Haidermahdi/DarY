import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/listing.dart';
import '../repositories/listings_repo.dart';
import '../services/firestore_service.dart';

class Seeder {
  final FirestoreService _firestoreService;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Seeder(this._firestoreService);

  Future<void> seedListings() async {
    try {
      // Load seed data from JSON
      final String jsonString = 
          await rootBundle.loadString('assets/seed_data.json');
      final List<dynamic> jsonList = json.decode(jsonString);

      final batch = _firestore.batch();
      int count = 0;

      for (var json in jsonList) {
        // Convert date strings to DateTime then to Timestamp
        final createdAt = DateTime.parse(json['createdAt']);
        final updatedAt = DateTime.parse(json['updatedAt']);
        
        json['createdAt'] = Timestamp.fromDate(createdAt);
        json['updatedAt'] = Timestamp.fromDate(updatedAt);

        final listing = Listing.fromJson(json);
        final listingData = listing.toJson();
        
        // Ensure timestamps are set correctly
        listingData['createdAt'] = Timestamp.fromDate(listing.createdAt);
        listingData['updatedAt'] = Timestamp.fromDate(listing.updatedAt);

        final docRef = _firestore.collection('properties').doc(listing.id);
        batch.set(docRef, listingData);
        count++;
      }

      await batch.commit();
      print('✅ تم استيراد $count إعلان بنجاح إلى Firestore!');
    } catch (e) {
      print('❌ خطأ في استيراد البيانات: $e');
      rethrow;
    }
  }

  Future<void> clearListings() async {
    try {
      final batch = _firestore.batch();
      final snapshot = await _firestore.collection('properties').get();

      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      print('✅ تم حذف جميع الإعلانات');
    } catch (e) {
      print('❌ خطأ في حذف البيانات: $e');
      rethrow;
    }
  }
}
