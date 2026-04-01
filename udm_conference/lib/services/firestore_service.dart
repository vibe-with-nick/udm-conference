import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firestoreServiceProvider = Provider<FirestoreService>((ref) => FirestoreService());

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> createDocument(String collection, String id, Map<String, dynamic> data) async {
    await _db.collection(collection).doc(id).set(data);
  }

  Future<DocumentSnapshot> getDocument(String collection, String id) async {
    return await _db.collection(collection).doc(id).get();
  }

  Future<void> updateDocument(String collection, String id, Map<String, dynamic> data) async {
    await _db.collection(collection).doc(id).update(data);
  }

  Future<void> deleteDocument(String collection, String id) async {
    await _db.collection(collection).doc(id).delete();
  }

  Future<QuerySnapshot> getCollection(String collection) async {
    return await _db.collection(collection).get();
  }

  Future<QuerySnapshot> getCollectionWhere(String collection, String field, dynamic value) async {
    return await _db.collection(collection).where(field, isEqualTo: value).get();
  }

  Stream<QuerySnapshot> streamCollection(String collection) {
    return _db.collection(collection).snapshots();
  }

  Stream<DocumentSnapshot> streamDocument(String collection, String id) {
    return _db.collection(collection).doc(id).snapshots();
  }

  Stream<QuerySnapshot> streamCollectionWhere(String collection, String field, dynamic value) {
    return _db.collection(collection).where(field, isEqualTo: value).snapshots();
  }

  Future<DocumentReference> addDocument(String collection, Map<String, dynamic> data) async {
    return await _db.collection(collection).add(data);
  }

  Future<void> incrementField(String collection, String id, String field, int value) async {
    await _db.collection(collection).doc(id).update({field: FieldValue.increment(value)});
  }
}
