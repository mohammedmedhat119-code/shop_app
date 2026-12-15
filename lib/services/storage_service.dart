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
  static const String _cachedProductsKey = 'cached_products';

  String? get token => _prefs.getString(_tokenKey);

  Future<void> saveToken(String token) => _prefs.setString(_tokenKey, token);

  Future<void> clearToken() => _prefs.remove(_tokenKey);

  bool get onboardingDone => _prefs.getBool(_onboardingKey) ?? false;

  Future<void> setOnboardingDone() => _prefs.setBool(_onboardingKey, true);

  bool get isDarkMode => _prefs.getBool(_darkModeKey) ?? false;

  Future<void> saveDarkMode(bool value) => _prefs.setBool(_darkModeKey, value);

  List<Product> get favorites => _readProducts(_favoritesKey);

  Future<void> saveFavorites(List<Product> products) {
    return _writeProducts(_favoritesKey, products);
  }

  List<Product> get cachedProducts => _readProducts(_cachedProductsKey);

  Future<void> saveCachedProducts(List<Product> products) {
    return _writeProducts(_cachedProductsKey, products);
  }

  List<Product> _readProducts(String key) {
    final saved = _prefs.getStringList(key) ?? [];
    return saved
        .map(
          (item) => Product.fromJson(jsonDecode(item) as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> _writeProducts(String key, List<Product> products) {
    return _prefs.setStringList(
      key,
      products.map((product) => jsonEncode(product.toJson())).toList(),
    );
  }
}
