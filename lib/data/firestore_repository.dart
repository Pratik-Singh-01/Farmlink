import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'repository.dart';

/// Cloud mode: farmers and buyers on different phones share one Firestore
/// database. Sorting is done in the app, so no composite indexes are needed.
class FirestoreRepository implements FarmRepository {
  final _db = FirebaseFirestore.instance;

  @override
  bool get isCloud => true;

  @override
  Future<void> ensureAuth() async {
    final auth = FirebaseAuth.instance;
    if (auth.currentUser == null) {
      await auth.signInAnonymously();
    }
  }

  @override
  String newId(String collection) => _db.collection(collection).doc().id;

  Query<Map<String, dynamic>> _query(
    String collection,
    String? field,
    Object? value,
    bool arrayContains,
  ) {
    Query<Map<String, dynamic>> q = _db.collection(collection);
    if (field != null) {
      q = arrayContains ? q.where(field, arrayContains: value) : q.where(field, isEqualTo: value);
    }
    return q;
  }

  Map<String, dynamic> _withId(DocumentSnapshot<Map<String, dynamic>> d) => {...?d.data(), 'id': d.id};

  @override
  Stream<List<Map<String, dynamic>>> watch(
    String collection, {
    String? field,
    Object? isEqualTo,
    bool arrayContains = false,
  }) =>
      _query(collection, field, isEqualTo, arrayContains).snapshots().map((s) => s.docs.map(_withId).toList());

  @override
  Future<List<Map<String, dynamic>>> query(
    String collection, {
    String? field,
    Object? isEqualTo,
  }) async {
    final s = await _query(collection, field, isEqualTo, false).get();
    return s.docs.map(_withId).toList();
  }

  @override
  Future<Map<String, dynamic>?> get(String collection, String id) async {
    final d = await _db.collection(collection).doc(id).get();
    return d.exists ? _withId(d) : null;
  }

  @override
  Future<void> set(String collection, String id, Map<String, dynamic> data) =>
      _db.collection(collection).doc(id).set({...data, 'id': id});

  @override
  Future<void> update(String collection, String id, Map<String, dynamic> data) =>
      _db.collection(collection).doc(id).set(data, SetOptions(merge: true));

  @override
  Future<void> delete(String collection, String id) => _db.collection(collection).doc(id).delete();
}
