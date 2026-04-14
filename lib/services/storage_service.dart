import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';

class StorageService {
  static const String _favoritesKey = 'favorite_cities';
  static const String _lastCityKey = 'last_city';
  static const String _languageKey = 'language';
  static const String _unitKey = 'unit';

  Future<List<FavoriteCity>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_favoritesKey);
    if (data == null) return [];
    final List<dynamic> list = json.decode(data);
    return list.map((e) => FavoriteCity.fromJson(e)).toList();
  }

  Future<void> addFavorite(FavoriteCity city) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();
    if (!favorites.any((f) => f.name == city.name && f.country == city.country)) {
      favorites.add(city);
      await prefs.setString(
          _favoritesKey, json.encode(favorites.map((e) => e.toJson()).toList()));
    }
  }

  Future<void> removeFavorite(FavoriteCity city) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();
    favorites.removeWhere(
        (f) => f.name == city.name && f.country == city.country);
    await prefs.setString(
        _favoritesKey, json.encode(favorites.map((e) => e.toJson()).toList()));
  }

  Future<bool> isFavorite(String name, String country) async {
    final favorites = await getFavorites();
    return favorites.any((f) => f.name == name && f.country == country);
  }

  Future<void> saveLastCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastCityKey, city);
  }

  Future<String?> getLastCity() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastCityKey);
  }

  Future<void> saveLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, lang);
  }

  Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_languageKey) ?? 'en';
  }
}
