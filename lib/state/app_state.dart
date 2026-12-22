import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config.dart';
import '../core/l10n.dart';
import '../data/local_repository.dart';
import '../data/repository.dart';
import '../models/models.dart';
import 'marketplace.dart';

class AppState extends ChangeNotifier {
  AppState({required this.repo}) : market = Marketplace(repo);

  final FarmRepository repo;
  final Marketplace market;
  late SharedPreferences _prefs;

  AppUser? user;
  String? lang;
  String _geminiKey = '';
  String? startupError;

  bool get isCloud => repo.isCloud;
  String get geminiKey => _geminiKey.isNotEmpty ? _geminiKey : AppConfig.geminiKey;
  bool get hasGeminiKey => geminiKey.isNotEmpty;
  bool get keyFromBuild => _geminiKey.isEmpty && AppConfig.geminiKey.isNotEmpty;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    lang = _prefs.getString('lang');
    Lang.current = lang ?? 'en';
    _geminiKey = _prefs.getString('gemini_key') ?? '';
    final saved = _prefs.getString('user');
    if (saved != null) {
      try {
        user = AppUser.fromMap(jsonDecode(saved) as Map<String, dynamic>);
      } catch (_) {
        user = null;
      }
    }
    try {
      await repo.ensureAuth();
      await market.seedIfEmpty();
    } catch (e) {
      startupError = '$e';
      debugPrint('Startup: $e');
    }
  }

  Future<void> setLang(String code) async {
    lang = code;
    Lang.current = code;
    await _prefs.setString('lang', code);
    notifyListeners();
  }

  Future<void> setGeminiKey(String key) async {
    _geminiKey = key.trim();
    await _prefs.setString('gemini_key', _geminiKey);
    notifyListeners();
  }

  Future<void> signIn(AppUser u) async {
    await market.saveUser(u);
    user = u;
    await _prefs.setString('user', jsonEncode(u.toMap()));
    notifyListeners();
  }

  Future<void> signOut() async {
    user = null;
    await _prefs.remove('user');
    market.clearCache();
    notifyListeners();
  }

  /// Demo mode only: wipe the device's data and load the demo set again.
  Future<void> resetDemoData() async {
    final r = repo;
    if (r is LocalRepository) {
      market.clearCache();
      await r.clearAll();
      await market.loadDemoData();
      notifyListeners();
    }
  }
}
