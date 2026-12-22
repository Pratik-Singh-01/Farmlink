import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import 'repository.dart';

/// Demo mode: every collection lives in memory and is saved to the device,
/// so the app works fully offline before Firebase is set up.
class LocalRepository implements FarmRepository {
  LocalRepository._(this._prefs, this._db);

  static const _key = 'farmlink_db_v1';

  final SharedPreferences _prefs;
  final Map<String, Map<String, Map<String, dynamic>>> _db;
  final _changes = StreamController<String>.broadcast();
  final _random = Random();

  static Future<LocalRepository> open() async {
    final prefs = await SharedPreferences.getInstance();
    final db = <String, Map<String, Map<String, dynamic>>>{};
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        decoded.forEach((collection, docs) {
          db[collection] = (docs as Map<String, dynamic>).map(
            (id, doc) => MapEntry(id, Map<String, dynamic>.from(doc as Map)),
          );
        });
      } catch (_) {
        // Corrupt store: start fresh; demo data is seeded again.
      }
    }
    return LocalRepository._(prefs, db);
  }

  @override
  bool get isCloud => false;

  @override
  Future<void> ensureAuth() async {}

  @override
  String newId(String collection) {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final suffix = List.generate(8, (_) => chars[_random.nextInt(chars.length)]).join();
    return '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}$suffix';
  }

  Map<String, dynamic> _copy(Map<String, dynamic> m) => jsonDecode(jsonEncode(m)) as Map<String, dynamic>;

  List<Map<String, dynamic>> _filter(
    String collection,
    String? field,
    Object? value,
    bool arrayContains,
  ) {
    final docs = _db[collection]?.values ?? const <Map<String, dynamic>>[];
    return docs
        .where((d) {
          if (field == null) return true;
          final v = d[field];
          if (arrayContains) return v is List && v.contains(value);
          return v == value;
        })
        .map(_copy)
        .toList();
  }

  Future<void> _commit(String collection) async {
    _changes.add(collection);
    await _prefs.setString(_key, jsonEncode(_db));
  }

  @override
  Stream<List<Map<String, dynamic>>> watch(
    String collection, {
    String? field,
    Object? isEqualTo,
    bool arrayContains = false,
  }) async* {
    yield _filter(collection, field, isEqualTo, arrayContains);
    await for (final changed in _changes.stream) {
      if (changed == collection) {
        yield _filter(collection, field, isEqualTo, arrayContains);
      }
    }
  }

  @override
  Future<List<Map<String, dynamic>>> query(
    String collection, {
    String? field,
    Object? isEqualTo,
  }) async =>
      _filter(collection, field, isEqualTo, false);

  @override
  Future<Map<String, dynamic>?> get(String collection, String id) async {
    final doc = _db[collection]?[id];
    return doc == null ? null : _copy(doc);
  }

  @override
  Future<void> set(String collection, String id, Map<String, dynamic> data) {
    _db.putIfAbsent(collection, () => {})[id] = _copy({...data, 'id': id});
    return _commit(collection);
  }

  @override
  Future<void> update(String collection, String id, Map<String, dynamic> data) {
    final docs = _db.putIfAbsent(collection, () => {});
    docs[id] = _copy({...?docs[id], ...data, 'id': id});
    return _commit(collection);
  }

  @override
  Future<void> delete(String collection, String id) {
    _db[collection]?.remove(id);
    return _commit(collection);
  }

  /// Wipes everything (Account > Reset demo data).
  Future<void> clearAll() async {
    final collections = _db.keys.toList();
    _db.clear();
    await _prefs.remove(_key);
    for (final c in collections) {
      _changes.add(c);
    }
  }
}
