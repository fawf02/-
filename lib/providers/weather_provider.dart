import 'package:flutter/foundation.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../services/storage_service.dart';
import '../services/location_service.dart';

enum WeatherStatus { initial, loading, loaded, error }

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  final StorageService _storageService = StorageService();
  final LocationService _locationService = LocationService();

  WeatherModel? _weather;
  List<ForecastDay> _forecast = [];
  List<FavoriteCity> _favorites = [];
  WeatherStatus _status = WeatherStatus.initial;
  String _errorMessage = '';
  String _currentLang = 'en';
  bool _isFavorite = false;

  WeatherModel? get weather => _weather;
  List<ForecastDay> get forecast => _forecast;
  List<FavoriteCity> get favorites => _favorites;
  WeatherStatus get status => _status;
  String get errorMessage => _errorMessage;
  String get currentLang => _currentLang;
  bool get isFavorite => _isFavorite;

  Future<void> init() async {
    _currentLang = await _storageService.getLanguage();
    await loadFavorites();

    // Try geolocation first
    final position = await _locationService.getCurrentPosition();
    if (position != null) {
      await fetchWeatherByCoords(position.latitude, position.longitude);
    } else {
      // Fall back to last city or default
      final lastCity = await _storageService.getLastCity();
      if (lastCity != null && lastCity.isNotEmpty) {
        await fetchWeatherByCity(lastCity);
      } else {
        await fetchWeatherByCity('Almaty');
      }
    }
  }

  Future<void> fetchWeatherByCity(String city) async {
    _status = WeatherStatus.loading;
    notifyListeners();
    try {
      _weather = await _weatherService.getWeatherByCity(city, lang: _currentLang);
      _forecast = await _weatherService.getForecastByCoords(
          _weather!.lat, _weather!.lon,
          lang: _currentLang);
      _isFavorite = await _storageService.isFavorite(
          _weather!.cityName, _weather!.country);
      await _storageService.saveLastCity(city);
      _status = WeatherStatus.loaded;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _status = WeatherStatus.error;
    }
    notifyListeners();
  }

  Future<void> fetchWeatherByCoords(double lat, double lon) async {
    _status = WeatherStatus.loading;
    notifyListeners();
    try {
      _weather = await _weatherService.getWeatherByCoords(lat, lon,
          lang: _currentLang);
      _forecast = await _weatherService.getForecastByCoords(lat, lon,
          lang: _currentLang);
      _isFavorite = await _storageService.isFavorite(
          _weather!.cityName, _weather!.country);
      _status = WeatherStatus.loaded;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _status = WeatherStatus.error;
    }
    notifyListeners();
  }

  Future<List<Map<String, dynamic>>> searchCities(String query) async {
    if (query.length < 2) return [];
    return _weatherService.searchCities(query);
  }

  Future<void> loadFavorites() async {
    _favorites = await _storageService.getFavorites();
    notifyListeners();
  }

  Future<void> toggleFavorite() async {
    if (_weather == null) return;
    final city = FavoriteCity(
      name: _weather!.cityName,
      country: _weather!.country,
      lat: _weather!.lat,
      lon: _weather!.lon,
    );
    if (_isFavorite) {
      await _storageService.removeFavorite(city);
    } else {
      await _storageService.addFavorite(city);
    }
    _isFavorite = !_isFavorite;
    await loadFavorites();
    notifyListeners();
  }

  Future<void> setLanguage(String lang) async {
    _currentLang = lang;
    await _storageService.saveLanguage(lang);
    notifyListeners();
    if (_weather != null) {
      await fetchWeatherByCoords(_weather!.lat, _weather!.lon);
    }
  }
}
