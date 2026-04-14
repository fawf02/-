import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import '../l10n/app_localizations.dart';

class SearchBarWidget extends StatefulWidget {
  const SearchBarWidget({super.key});

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<Map<String, dynamic>> _results = [];
  bool _isSearching = false;
  bool _showResults = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.length < 2) {
      setState(() { _results = []; _showResults = false; });
      return;
    }
    setState(() => _isSearching = true);
    final provider = context.read<WeatherProvider>();
    final results = await provider.searchCities(query);
    if (mounted) {
      setState(() {
        _results = results;
        _isSearching = false;
        _showResults = results.isNotEmpty;
      });
    }
  }

  void _selectCity(Map<String, dynamic> city) {
    _controller.clear();
    setState(() { _results = []; _showResults = false; });
    _focusNode.unfocus();
    context.read<WeatherProvider>().fetchWeatherByCoords(
      city['lat'].toDouble(),
      city['lon'].toDouble(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
          ),
          child: Row(
            children: [
              const SizedBox(width: 16),
              const Icon(Icons.search, color: Colors.white70, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  onChanged: _search,
                  onSubmitted: (v) {
                    if (v.isNotEmpty) {
                      context.read<WeatherProvider>().fetchWeatherByCity(v);
                      _controller.clear();
                      setState(() { _showResults = false; _results = []; });
                      _focusNode.unfocus();
                    }
                  },
                  style: GoogleFonts.nunito(color: Colors.white, fontSize: 16),
                  decoration: InputDecoration(
                    hintText: loc.searchHint,
                    hintStyle: GoogleFonts.nunito(color: Colors.white54, fontSize: 16),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  cursorColor: Colors.white,
                ),
              ),
              if (_isSearching)
                const Padding(
                  padding: EdgeInsets.only(right: 14),
                  child: SizedBox(
                    width: 18, height: 18,
                    child: CircularProgressIndicator(
                      color: Colors.white60, strokeWidth: 2,
                    ),
                  ),
                )
              else if (_controller.text.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    _controller.clear();
                    setState(() { _results = []; _showResults = false; });
                  },
                  child: const Padding(
                    padding: EdgeInsets.only(right: 14),
                    child: Icon(Icons.close, color: Colors.white60, size: 20),
                  ),
                ),
            ],
          ),
        ),
        if (_showResults)
          Container(
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF1A2744).withOpacity(0.97),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.15), width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: _results.map((city) {
                final name = city['name'] as String;
                final country = city['country'] as String;
                final state = city['state'] as String;
                return InkWell(
                  onTap: () => _selectCity(city),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.white54, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: GoogleFonts.nunito(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                state.isNotEmpty ? '$state, $country' : country,
                                style: GoogleFonts.nunito(
                                  color: Colors.white54,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}
