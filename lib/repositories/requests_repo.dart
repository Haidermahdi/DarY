import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/request.dart';
import '../models/listing.dart';
import '../services/firestore_service.dart';

class RequestsFilters {
  final String? city;
  final RequestIntent? intent;
  final PropertyType? propertyType;

  RequestsFilters({
    this.city,
    this.intent,
    this.propertyType,
  });
}

class RequestsRepo {
  final FirestoreService _firestoreService;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  RequestsRepo(this._firestoreService);

  Future<void> create(Request request) async {
    final requestData = request.toJson();
    requestData['createdAt'] = FieldValue.serverTimestamp();
    await _firestore.collection('requests').doc(request.id).set(requestData);
  }

  Stream<List<Request>> fetch({int page = 0, RequestsFilters? filters}) {
    Query query = _firestore.collection('requests');

    if (filters != null) {
      if (filters.city != null) {
        query = query.where('city', isEqualTo: filters.city);
      }
      if (filters.intent != null) {
        query = query.where('intent', isEqualTo: filters.intent!.value);
      }
      if (filters.propertyType != null) {
        query = query.where('propertyType',
            isEqualTo: filters.propertyType!.value);
      }
    }

    query = query
        .where('status', isEqualTo: 'open')
        .orderBy('createdAt', descending: true)
        .limit(20);

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Request.fromJson({...data, 'id': doc.id});
      }).toList();
    });
  }

  Future<Request?> getById(String id) async {
    final doc = await _firestore.collection('requests').doc(id).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      return Request.fromJson({...data, 'id': doc.id});
    }
    return null;
  }

  Future<void> update(String requestId, Map<String, dynamic> data) async {
    await _firestore.collection('requests').doc(requestId).update(data);
  }

  Future<void> delete(String requestId) async {
    await _firestore.collection('requests').doc(requestId).delete();
  }
}

final requestsRepoProvider = Provider<RequestsRepo>((ref) {
  return RequestsRepo(ref.watch(firestoreServiceProvider));
});

