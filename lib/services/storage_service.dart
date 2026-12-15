import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

class StorageService {
  const StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String _tokenKey = 'token';
  static const String _onboardingKey = 'onboarding_done';
  static const String _favoritesKey = 'favorites';
  static const String _darkModeKey = 'dark_mode';

  String? get token => _prefs.getString(_tokenKey);

  Future<void> saveToken(String token) => _prefs.setString(_tokenKey, token);

  Future<void> clearToken() => _prefs.remove(_tokenKey);

  bool get onboardingDone => _prefs.getBool(_onboardingKey) ?? false;

  Future<void> setOnboardingDone() => _prefs.setBool(_onboardingKey, true);

  bool get isDarkMode => _prefs.getBool(_darkModeKey) ?? false;

  Future<void> saveDarkMode(bool value) => _prefs.setBool(_darkModeKey, value);

  List<Product> get favorites {
    final saved = _prefs.getStringList(_favoritesKey) ?? [];
    return saved
        .map(
          (item) => Product.fromJson(jsonDecode(item) as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> saveFavorites(List<Product> products) {
    return _prefs.setStringList(
      _favoritesKey,
      products.map((product) => jsonEncode(product.toJson())).toList(),
    );
  }
}
