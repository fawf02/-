import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String _geoUrl = 'https://api.openweathermap.org/geo/1.0';

  // Replace with your OpenWeatherMap API key
  static const String apiKey = 'afe1bade3c1acef82c204c316a494a41';

  Future<WeatherModel> getWeatherByCity(String city, {String lang = 'en'}) async {
    final url = Uri.parse(
        '$_baseUrl/weather?q=$city&appid=$apiKey&units=metric&lang=$lang');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return WeatherModel.fromJson(json.decode(response.body));
    } else if (response.statusCode == 404) {
      throw Exception('City not found');
    } else {
      throw Exception('Failed to load weather: ${response.statusCode}');
    }
  }

  Future<WeatherModel> getWeatherByCoords(double lat, double lon,
      {String lang = 'en'}) async {
    final url = Uri.parse(
        '$_baseUrl/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric&lang=$lang');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return WeatherModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load weather: ${response.statusCode}');
    }
  }

  Future<List<ForecastDay>> getForecastByCoords(double lat, double lon,
      {String lang = 'en'}) async {
    final url = Uri.parse(
        '$_baseUrl/forecast?lat=$lat&lon=$lon&appid=$apiKey&units=metric&lang=$lang&cnt=40');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> list = data['list'];

      // Group by day and pick midday forecast
      Map<String, List<dynamic>> byDay = {};
      for (var item in list) {
        final date = DateTime.fromMillisecondsSinceEpoch(item['dt'] * 1000);
        final key = '${date.year}-${date.month}-${date.day}';
        byDay.putIfAbsent(key, () => []).add(item);
      }

      return byDay.entries.take(7).map((entry) {
        final items = entry.value;
        // Find midday entry (closest to 12:00)
        items.sort((a, b) {
          final ta = DateTime.fromMillisecondsSinceEpoch(a['dt'] * 1000);
          final tb = DateTime.fromMillisecondsSinceEpoch(b['dt'] * 1000);
          return (ta.hour - 12).abs().compareTo((tb.hour - 12).abs());
        });
        final mid = items.first;
        final tempMin = items
            .map((i) => (i['main']['temp_min'] as num).toDouble())
            .reduce((a, b) => a < b ? a : b);
        final tempMax = items
            .map((i) => (i['main']['temp_max'] as num).toDouble())
            .reduce((a, b) => a > b ? a : b);

        return ForecastDay(
          date: DateTime.fromMillisecondsSinceEpoch(mid['dt'] * 1000),
          tempMin: tempMin,
          tempMax: tempMax,
          description: mid['weather'][0]['description'],
          icon: mid['weather'][0]['icon'],
          humidity: mid['main']['humidity'],
          windSpeed: (mid['wind']['speed'] as num).toDouble(),
          pop: (mid['pop'] as num?)?.toDouble() ?? 0,
        );
      }).toList();
    } else {
      throw Exception('Failed to load forecast: ${response.statusCode}');
    }
  }

  Future<List<Map<String, dynamic>>> searchCities(String query) async {
    final url =
        Uri.parse('$_geoUrl/direct?q=$query&limit=5&appid=$apiKey');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data
          .map((e) => {
                'name': e['name'],
                'country': e['country'],
                'lat': e['lat'],
                'lon': e['lon'],
                'state': e['state'] ?? '',
              })
          .toList();
    }
    return [];
  }
}
