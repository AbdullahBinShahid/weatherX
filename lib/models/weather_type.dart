/// Dummy weather types for UI. Will be replaced with API data later.
enum WeatherType {
  sunny,
  cloudy,
  rainy,
  snowy,
  partlyCloudy,
  stormy,
  foggy,
}

extension WeatherTypeExtension on WeatherType {
  String get displayName {
    switch (this) {
      case WeatherType.sunny:
        return 'Sunny';
      case WeatherType.partlyCloudy:
        return 'Partly Cloudy';
      case WeatherType.cloudy:
        return 'Cloudy';
      case WeatherType.rainy:
        return 'Rainy';
      case WeatherType.snowy:
        return 'Snowy';
      case WeatherType.stormy:
        return 'Stormy';
      case WeatherType.foggy:
        return 'Foggy';
    }
  }

  String get dummyDescription {
    switch (this) {
      case WeatherType.sunny:
        return 'Perfect day in Karachi!';
      case WeatherType.partlyCloudy:
        return 'A few clouds in the sky';
      case WeatherType.cloudy:
        return 'Overcast';
      case WeatherType.rainy:
        return 'Don\'t forget your umbrella';
      case WeatherType.snowy:
        return 'Bundle up!';
      case WeatherType.stormy:
        return 'Stay safe indoors';
      case WeatherType.foggy:
        return 'Low visibility';
    }
  }
}
