import 'package:flutter/material.dart';

class WeatherUtils {
  static List<Color> getGradientColors(String icon, bool isDay) {
    if (!isDay) {
      return [const Color(0xFF0A0E27), const Color(0xFF1A1A4E), const Color(0xFF2D2B6B)];
    }
    // Based on weather icon
    if (icon.startsWith('01')) {
      // Clear sky
      return [const Color(0xFF1E90FF), const Color(0xFF87CEEB), const Color(0xFFFFD700)];
    } else if (icon.startsWith('02') || icon.startsWith('03')) {
      // Few/scattered clouds
      return [const Color(0xFF4682B4), const Color(0xFF87CEEB), const Color(0xFFB0C4DE)];
    } else if (icon.startsWith('04')) {
      // Broken/overcast clouds
      return [const Color(0xFF708090), const Color(0xFF778899), const Color(0xFFB0B8C1)];
    } else if (icon.startsWith('09') || icon.startsWith('10')) {
      // Rain
      return [const Color(0xFF2C3E50), const Color(0xFF34495E), const Color(0xFF4A6FA5)];
    } else if (icon.startsWith('11')) {
      // Thunderstorm
      return [const Color(0xFF1C1C2E), const Color(0xFF2D2D44), const Color(0xFF4A4A6A)];
    } else if (icon.startsWith('13')) {
      // Snow
      return [const Color(0xFFB0C4DE), const Color(0xFFADD8E6), const Color(0xFFE0F0FF)];
    } else if (icon.startsWith('50')) {
      // Mist/fog
      return [const Color(0xFF808080), const Color(0xFFA9A9A9), const Color(0xFFD3D3D3)];
    }
    return [const Color(0xFF1E90FF), const Color(0xFF87CEEB), const Color(0xFFFFD700)];
  }

  static Color getTextColor(String icon, bool isDay) {
    if (!isDay) return Colors.white;
    if (icon.startsWith('04') || icon.startsWith('50')) return Colors.white;
    return Colors.white;
  }

  static String formatTemp(double temp) => '${temp.round()}°';

  static String formatWindSpeed(double speed) => '${speed.toStringAsFixed(1)} m/s';

  static String formatPressure(int pressure) => '$pressure hPa';

  static String formatVisibility(int visibility) {
    if (visibility >= 1000) {
      return '${(visibility / 1000).toStringAsFixed(1)} km';
    }
    return '$visibility m';
  }

  static String formatTime(DateTime time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
