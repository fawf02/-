import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/weather_model.dart';
import '../l10n/app_localizations.dart';
import '../utils/weather_utils.dart';

class ForecastCard extends StatelessWidget {
  final ForecastDay day;
  final bool isFirst;

  const ForecastCard({super.key, required this.day, this.isFirst = false});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Container(
      width: 80,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: isFirst
            ? Colors.white.withOpacity(0.25)
            : Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isFirst
              ? Colors.white.withOpacity(0.5)
              : Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            isFirst ? loc.today : loc.dayName(day.date),
            style: GoogleFonts.nunito(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          CachedNetworkImage(
            imageUrl: day.iconUrl,
            width: 44,
            height: 44,
            errorWidget: (_, __, ___) => const Icon(
              Icons.cloud,
              color: Colors.white54,
              size: 32,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            WeatherUtils.formatTemp(day.tempMax),
            style: GoogleFonts.nunito(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            WeatherUtils.formatTemp(day.tempMin),
            style: GoogleFonts.nunito(
              color: Colors.white54,
              fontSize: 13,
            ),
          ),
          if (day.pop > 0.1) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.water_drop, color: Color(0xFF7EC8E3), size: 10),
                const SizedBox(width: 2),
                Text(
                  '${(day.pop * 100).round()}%',
                  style: GoogleFonts.nunito(
                    color: const Color(0xFF7EC8E3),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
