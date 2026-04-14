import 'package:flutter/material.dart';

class AppLocalizations {
  final String lang;
  AppLocalizations(this.lang);

  static AppLocalizations of(BuildContext context) {
    final provider = context.findAncestorWidgetOfExactType<_LocalizationsInheritedWidget>();
    return provider?.localizations ?? AppLocalizations('en');
  }

  String get appTitle => _t({'en': 'WeatherNow', 'ru': 'ПогодаNow', 'kz': 'АуаRайы'});
  String get searchHint => _t({'en': 'Search city...', 'ru': 'Поиск города...', 'kz': 'Қала іздеу...'});
  String get feelsLike => _t({'en': 'Feels like', 'ru': 'Ощущается', 'kz': 'Сезіледі'});
  String get humidity => _t({'en': 'Humidity', 'ru': 'Влажность', 'kz': 'Ылғалдылық'});
  String get wind => _t({'en': 'Wind', 'ru': 'Ветер', 'kz': 'Жел'});
  String get pressure => _t({'en': 'Pressure', 'ru': 'Давление', 'kz': 'Қысым'});
  String get visibility => _t({'en': 'Visibility', 'ru': 'Видимость', 'kz': 'Көрінімділік'});
  String get favorites => _t({'en': 'Favorites', 'ru': 'Избранное', 'kz': 'Таңдаулылар'});
  String get forecast => _t({'en': '7-Day Forecast', 'ru': 'Прогноз на 7 дней', 'kz': '7 күндік болжам'});
  String get cityNotFound => _t({'en': 'City not found', 'ru': 'Город не найден', 'kz': 'Қала табылмады'});
  String get noFavorites => _t({'en': 'No favorites yet.\nSearch a city and tap ♡', 'ru': 'Избранных нет.\nНайдите город и нажмите ♡', 'kz': 'Таңдаулылар жоқ.\nҚала іздеп ♡ басыңыз'});
  String get language => _t({'en': 'Language', 'ru': 'Язык', 'kz': 'Тіл'});
  String get settings => _t({'en': 'Settings', 'ru': 'Настройки', 'kz': 'Параметрлер'});
  String get sunrise => _t({'en': 'Sunrise', 'ru': 'Восход', 'kz': 'Күн шығуы'});
  String get sunset => _t({'en': 'Sunset', 'ru': 'Закат', 'kz': 'Күн батуы'});
  String get today => _t({'en': 'Today', 'ru': 'Сегодня', 'kz': 'Бүгін'});
  String get tryAgain => _t({'en': 'Try Again', 'ru': 'Повторить', 'kz': 'Қайталау'});
  String get errorLoading => _t({'en': 'Error loading weather', 'ru': 'Ошибка загрузки погоды', 'kz': 'Ауа райын жүктеу қатесі'});

  String _t(Map<String, String> map) => map[lang] ?? map['en'] ?? '';

  String dayName(DateTime date) {
    final days = {
      'en': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
      'ru': ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'],
      'kz': ['Дс', 'Сс', 'Ср', 'Бс', 'Жм', 'Сб', 'Жк'],
    };
    final d = date.weekday - 1;
    return (days[lang] ?? days['en']!)[d];
  }
}

class _LocalizationsInheritedWidget extends InheritedWidget {
  final AppLocalizations localizations;
  const _LocalizationsInheritedWidget({
    required this.localizations,
    required super.child,
  });

  @override
  bool updateShouldNotify(_LocalizationsInheritedWidget old) =>
      localizations.lang != old.localizations.lang;
}

class LocalizationsWrapper extends StatelessWidget {
  final String lang;
  final Widget child;
  const LocalizationsWrapper({super.key, required this.lang, required this.child});

  @override
  Widget build(BuildContext context) {
    return _LocalizationsInheritedWidget(
      localizations: AppLocalizations(lang),
      child: child,
    );
  }
}
