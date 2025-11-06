import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<T> collection<T>(String path) {
    return _firestore.collection(path).withConverter<T>(
      fromFirestore: (snapshot, _) => snapshot.data()! as T,
      toFirestore: (value, _) => value as Map<String, dynamic>,
    );
  }

  Future<void> setDoc(String collection, String docId, Map<String, dynamic> data) {
    return _firestore.collection(collection).doc(docId).set(data);
  }

  Future<void> updateDoc(String collection, String docId, Map<String, dynamic> data) {
    return _firestore.collection(collection).doc(docId).update(data);
  }

  Future<void> deleteDoc(String collection, String docId) {
    return _firestore.collection(collection).doc(docId).delete();
  }

  Future<DocumentSnapshot> getDoc(String collection, String docId) {
    return _firestore.collection(collection).doc(docId).get();
  }

  Stream<DocumentSnapshot> docStream(String collection, String docId) {
    return _firestore.collection(collection).doc(docId).snapshots();
  }

  Stream<QuerySnapshot> collectionStream(String collection) {
    return _firestore.collection(collection).snapshots();
  }
}

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

