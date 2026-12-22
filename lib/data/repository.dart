/// A small document store. Two implementations:
///  * [LocalRepository]: demo mode, data saved on the device.
///  * [FirestoreRepository]: cloud mode, shared through Firebase.
/// Business rules live in Marketplace, so both behave the same.
abstract class FarmRepository {
  bool get isCloud;

  /// Signs in to the backend if it needs it (anonymous auth on Firebase).
  Future<void> ensureAuth();

  String newId(String collection);

  /// Live list of documents in [collection], optionally filtered by
  /// `field == isEqualTo`, or `field arrayContains isEqualTo`.
  Stream<List<Map<String, dynamic>>> watch(
    String collection, {
    String? field,
    Object? isEqualTo,
    bool arrayContains = false,
  });

  Future<List<Map<String, dynamic>>> query(
    String collection, {
    String? field,
    Object? isEqualTo,
  });

  Future<Map<String, dynamic>?> get(String collection, String id);

  /// Writes the whole document.
  Future<void> set(String collection, String id, Map<String, dynamic> data);

  /// Changes only the given fields.
  Future<void> update(String collection, String id, Map<String, dynamic> data);

  Future<void> delete(String collection, String id);
}
