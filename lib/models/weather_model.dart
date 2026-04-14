class WeatherModel {
  final String cityName;
  final String country;
  final double temperature;
  final double feelsLike;
  final String description;
  final String icon;
  final int humidity;
  final double windSpeed;
  final int pressure;
  final double lat;
  final double lon;
  final DateTime sunrise;
  final DateTime sunset;
  final int visibility;

  WeatherModel({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.description,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.lat,
    required this.lon,
    required this.sunrise,
    required this.sunset,
    required this.visibility,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      cityName: json['name'] ?? '',
      country: json['sys']?['country'] ?? '',
      temperature: (json['main']?['temp'] ?? 0).toDouble(),
      feelsLike: (json['main']?['feels_like'] ?? 0).toDouble(),
      description: json['weather']?[0]?['description'] ?? '',
      icon: json['weather']?[0]?['icon'] ?? '01d',
      humidity: json['main']?['humidity'] ?? 0,
      windSpeed: (json['wind']?['speed'] ?? 0).toDouble(),
      pressure: json['main']?['pressure'] ?? 0,
      lat: (json['coord']?['lat'] ?? 0).toDouble(),
      lon: (json['coord']?['lon'] ?? 0).toDouble(),
      sunrise: DateTime.fromMillisecondsSinceEpoch(
        ((json['sys']?['sunrise'] ?? 0) * 1000).toInt(),
      ),
      sunset: DateTime.fromMillisecondsSinceEpoch(
        ((json['sys']?['sunset'] ?? 0) * 1000).toInt(),
      ),
      visibility: json['visibility'] ?? 0,
    );
  }

  String get iconUrl => 'https://openweathermap.org/img/wn/\$icon@2x.png';

  bool get isDay {
    final now = DateTime.now();
    return now.isAfter(sunrise) && now.isBefore(sunset);
  }
}

class ForecastDay {
  final DateTime date;
  final double tempMin;
  final double tempMax;
  final String description;
  final String icon;
  final int humidity;
  final double windSpeed;
  final double pop;

  ForecastDay({
    required this.date,
    required this.tempMin,
    required this.tempMax,
    required this.description,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
    required this.pop,
  });

  String get iconUrl => 'https://openweathermap.org/img/wn/\$icon@2x.png';
}

class FavoriteCity {
  final String name;
  final String country;
  final double lat;
  final double lon;

  FavoriteCity({
    required this.name,
    required this.country,
    required this.lat,
    required this.lon,
  });

  factory FavoriteCity.fromJson(Map<String, dynamic> json) {
    return FavoriteCity(
      name: json['name'],
      country: json['country'],
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'country': country,
    'lat': lat,
    'lon': lon,
  };

  String get displayName => '\$name, \$country';
}