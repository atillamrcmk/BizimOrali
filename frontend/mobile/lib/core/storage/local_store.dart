import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Hassas olmayan yerel veri: tercihler ve önbellek.
/// `user.` ile başlayan anahtarlar hesaba özeldir, oturum değişince silinir.
class LocalStore {
  LocalStore(this._prefs);
  final SharedPreferences _prefs;

  static const userPrefix = 'user.';

  String? getString(String key) => _prefs.getString(key);
  Future<void> setString(String key, String value) => _prefs.setString(key, value);
  bool getBool(String key) => _prefs.getBool(key) ?? false;
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);
  Future<void> remove(String key) => _prefs.remove(key);

  Object? getJson(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null; // bozuk önbellek yok sayılır
    }
  }

  Future<void> setJson(String key, Object value) => _prefs.setString(key, jsonEncode(value));

  Future<void> clearUserData() async {
    for (final key in _prefs.getKeys().where((k) => k.startsWith(userPrefix)).toList()) {
      await _prefs.remove(key);
    }
  }
}

final localStoreProvider = Provider<LocalStore>((ref) => throw UnimplementedError('bootstrap içinde verilir'));
