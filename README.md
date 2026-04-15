<<<<<<< HEAD
# 🌤️ WeatherNow — Flutter Weather App

A beautiful, feature-rich weather application with multi-language support (EN / RU / KZ).

---

## 📱 Features

| Feature | Details |
|---|---|
| 🌡️ Current weather | Temperature, feels like, description, icon |
| 💧 Humidity | Real-time humidity percentage |
| 💨 Wind speed | Wind speed in m/s |
| 🌡 Pressure | Atmospheric pressure in hPa |
| 👁️ Visibility | Visibility distance |
| 🌅 Sunrise / Sunset | Exact times |
| 📅 7-day forecast | Daily min/max, rain probability |
| 🔍 City search | Live autocomplete with geo search |
| ❤️ Favorites | Save and manage favorite cities |
| 📍 Auto-location | Detects city at launch via GPS |
| 🌐 3 Languages | English, Russian, Kazakh |
| 🎨 Dynamic UI | Gradient changes with weather/time |

---

## 🚀 Getting Started

### 1. Get an API Key

Sign up for a **free** key at [openweathermap.org](https://openweathermap.org/api)

The free tier includes:
- Current weather API
- 5-day / 3-hour forecast API
- Geocoding API

### 2. Add your API key

Open `lib/services/weather_service.dart` and replace:

```dart
static const String apiKey = 'YOUR_OPENWEATHERMAP_API_KEY';
```

with your actual key:

```dart
static const String apiKey = 'abc123yourkeyhere';
```

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Run the app

```bash
flutter run
```

---

## 📁 Project Structure

```
lib/
├── main.dart                    # App entry point
├── models/
│   └── weather_model.dart       # WeatherModel, ForecastDay, FavoriteCity
├── services/
│   ├── weather_service.dart     # OpenWeatherMap API calls
│   ├── storage_service.dart     # SharedPreferences (favorites, language)
│   └── location_service.dart   # GPS/geolocator
├── providers/
│   └── weather_provider.dart   # ChangeNotifier state management
├── screens/
│   ├── home_screen.dart         # Main screen
│   └── favorites_screen.dart   # Favorites list
├── widgets/
│   ├── search_bar_widget.dart   # Live search with dropdown
│   ├── weather_detail_card.dart # Humidity/wind/pressure card
│   └── forecast_card.dart      # 7-day forecast card
├── l10n/
│   └── app_localizations.dart  # EN / RU / KZ strings
└── utils/
    └── weather_utils.dart       # Gradient colors, formatting helpers
```

---

## 🎨 UI / Design

- **Dynamic gradients** — background color changes based on weather condition and day/night
- **Glassmorphism cards** — frosted glass effect with border highlights
- **Smooth animations** — fade-in on weather load, animated favorite toggle
- **Google Fonts (Nunito)** — clean, rounded, readable typography
- **Cached network images** — fast weather icon loading

### Weather → Color mapping

| Condition | Gradient |
|---|---|
| Clear (day) | Blue → Sky blue → Gold |
| Cloudy | Steel blue → Light steel |
| Rain | Dark blue-grey → Navy |
| Thunderstorm | Very dark navy |
| Snow | Light blue → Ice white |
| Fog/Mist | Grey tones |
| Night (any) | Deep navy → Midnight blue |

---

## 📦 Dependencies

```yaml
provider: ^6.1.1           # State management
http: ^1.1.0               # HTTP requests
geolocator: ^11.0.0        # GPS location
geocoding: ^3.0.0          # Reverse geocoding
shared_preferences: ^2.2.2 # Local storage
google_fonts: ^6.1.0       # Nunito font
cached_network_image: ^3.3.0 # Icon caching
shimmer: ^3.0.0            # Loading skeletons
intl: ^0.19.0              # Date formatting
```

---

## 🔧 Permissions

### Android (`AndroidManifest.xml`)
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

### iOS (`Info.plist`)
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>WeatherNow uses your location to show local weather automatically.</string>
```

---

## 🌍 Language Support

Switch languages in the top-left corner of the home screen:

| Code | Language | Example |
|---|---|---|
| `en` | English | "Feels like" |
| `ru` | Russian | "Ощущается" |
| `kz` | Kazakh | "Сезіледі" |

Language preference is saved locally and persists across sessions.
Weather descriptions from OpenWeatherMap are also localized (API-level).

---

## 📝 Notes

- The app automatically tries GPS at startup, then falls back to your last searched city, then defaults to **Almaty**
- Favorites are stored locally — no account needed
- All weather data is from OpenWeatherMap (free tier is sufficient)
=======
# -
СРО
>>>>>>> ff126c30c0f2d7a7ff80aa7e5ae64959039df6d2
