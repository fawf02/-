import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/weather_provider.dart';
import '../l10n/app_localizations.dart';
import '../utils/weather_utils.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/weather_detail_card.dart';
import '../widgets/forecast_card.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeInOut);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeatherProvider>().init().then((_) {
        if (mounted) _animController.forward();
      });
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherProvider>(
      builder: (context, provider, _) {
        final weather = provider.weather;
        final colors = weather != null
            ? WeatherUtils.getGradientColors(weather.icon, weather.isDay)
            : [const Color(0xFF1E3C72), const Color(0xFF2A5298), const Color(0xFF4A90D9)];

        return AnimatedContainer(
          duration: const Duration(milliseconds: 1000),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: _buildBody(context, provider),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, WeatherProvider provider) {
    final loc = AppLocalizations.of(context);

    if (provider.status == WeatherStatus.loading &&
        provider.weather == null) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (provider.status == WeatherStatus.error && provider.weather == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SearchBarWidget(),
              const SizedBox(height: 40),
              const Icon(Icons.cloud_off, color: Colors.white54, size: 72),
              const SizedBox(height: 16),
              Text(
                provider.errorMessage.isEmpty
                    ? loc.errorLoading
                    : provider.errorMessage,
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(color: Colors.white70, fontSize: 18),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: () => provider.init(),
                child: Text(loc.tryAgain, style: GoogleFonts.nunito(fontSize: 16)),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            _buildTopBar(context, provider, loc),
            const SizedBox(height: 16),
            const SearchBarWidget(),
            if (provider.weather != null) ...[
              const SizedBox(height: 30),
              // Оставляем только саму функцию отрисовки погоды
              _buildWeatherMain(context, provider, loc),
              const SizedBox(height: 28),
              _buildDetailGrid(context, provider, loc),
              const SizedBox(height: 28),
              _buildForecastSection(context, provider, loc),
              const SizedBox(height: 30),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(
      BuildContext context, WeatherProvider provider, AppLocalizations loc) {
    return Row(
      children: [
        // Language switcher
        _LanguageButton(
          lang: 'en',
          label: 'EN',
          current: provider.currentLang,
          onTap: () => provider.setLanguage('en'),
        ),
        const SizedBox(width: 8),
        _LanguageButton(
          lang: 'ru',
          label: 'RU',
          current: provider.currentLang,
          onTap: () => provider.setLanguage('ru'),
        ),
        const SizedBox(width: 8),
        _LanguageButton(
          lang: 'kz',
          label: 'KZ',
          current: provider.currentLang,
          onTap: () => provider.setLanguage('kz'),
        ),
        const Spacer(),
        // Favorites button
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF1E3C72),
                      const Color(0xFF2A5298),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const FavoritesScreen(),
              ),
            ),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.25), width: 1),
            ),
            child: Row(
              children: [
                const Icon(Icons.favorite, color: Colors.red, size: 16),
                const SizedBox(width: 6),
                Text(
                  '${provider.favorites.length}',
                  style: GoogleFonts.nunito(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWeatherMain(
      BuildContext context, WeatherProvider provider, AppLocalizations loc) {
    final weather = provider.weather!;
    return Column(
      children: [
        // City name + favorite toggle
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_on, color: Colors.white70, size: 20),
            const SizedBox(width: 6),
            Text(
              '${weather.cityName}, ${weather.country}',
              style: GoogleFonts.nunito(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => provider.toggleFavorite(),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Icon(
                  provider.isFavorite
                      ? Icons.favorite
                      : Icons.favorite_border,
                  key: ValueKey(provider.isFavorite),
                  color: provider.isFavorite ? Colors.red : Colors.white60,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Weather icon
        CachedNetworkImage(
          imageUrl: weather.iconUrl,
          width: 100,
          height: 100,
          errorWidget: (_, __, ___) => const Icon(
            Icons.wb_cloudy,
            color: Colors.white54,
            size: 80,
          ),
        ),
        const SizedBox(height: 8),
        // Main temperature
        Text(
          WeatherUtils.formatTemp(weather.temperature),
          style: GoogleFonts.nunito(
            color: Colors.white,
            fontSize: 88,
            fontWeight: FontWeight.w800,
            height: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        // Description
        Text(
          weather.description.toUpperCase(),
          style: GoogleFonts.nunito(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 2.5,
          ),
        ),
        const SizedBox(height: 8),
        // Feels like
        Text(
          '${loc.feelsLike} ${WeatherUtils.formatTemp(weather.feelsLike)}',
          style: GoogleFonts.nunito(
            color: Colors.white60,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 16),
        // Sunrise / Sunset
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _SunInfo(
              icon: Icons.wb_twilight,
              label: loc.sunrise,
              value: WeatherUtils.formatTime(weather.sunrise),
            ),
            Container(
              height: 30,
              width: 1,
              color: Colors.white30,
              margin: const EdgeInsets.symmetric(horizontal: 24),
            ),
            _SunInfo(
              icon: Icons.nights_stay,
              label: loc.sunset,
              value: WeatherUtils.formatTime(weather.sunset),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailGrid(
      BuildContext context, WeatherProvider provider, AppLocalizations loc) {
    final weather = provider.weather!;
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 2.5,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      children: [
        WeatherDetailCard(
          icon: Icons.water_drop,
          label: loc.humidity,
          value: '${weather.humidity}%',
          color: const Color(0xFF7EC8E3),
        ),
        WeatherDetailCard(
          icon: Icons.air,
          label: loc.wind,
          value: WeatherUtils.formatWindSpeed(weather.windSpeed),
          color: const Color(0xFF98F5E1),
        ),
        WeatherDetailCard(
          icon: Icons.compress,
          label: loc.pressure,
          value: WeatherUtils.formatPressure(weather.pressure),
          color: const Color(0xFFFFD166),
        ),
        WeatherDetailCard(
          icon: Icons.visibility,
          label: loc.visibility,
          value: WeatherUtils.formatVisibility(weather.visibility),
          color: const Color(0xFFFF9A9E),
        ),
      ],
    );
  }

  Widget _buildForecastSection(
      BuildContext context, WeatherProvider provider, AppLocalizations loc) {
    if (provider.forecast.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          loc.forecast,
          style: GoogleFonts.nunito(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: provider.forecast.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) => ForecastCard(
              day: provider.forecast[index],
              isFirst: index == 0,
            ),
          ),
        ),
      ],
    );
  }
}

class _LanguageButton extends StatelessWidget {
  final String lang;
  final String label;
  final String current;
  final VoidCallback onTap;

  const _LanguageButton({
    required this.lang,
    required this.label,
    required this.current,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = lang == current;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive
              ? Colors.white.withOpacity(0.3)
              : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? Colors.white : Colors.transparent,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.nunito(
            color: isActive ? Colors.white : Colors.white60,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _SunInfo extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SunInfo({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.amber, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.nunito(color: Colors.white54, fontSize: 11),
        ),
        Text(
          value,
          style: GoogleFonts.nunito(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
