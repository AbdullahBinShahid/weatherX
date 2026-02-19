import 'weather_type.dart';

/// Live weather data from OpenWeatherMap (or fallback dummy).
class WeatherData {
  const WeatherData({
    required this.cityName,
    required this.temperatureCelsius,
    required this.feelsLikeCelsius,
    required this.weatherType,
    required this.description,
    required this.humidityPercent,
    required this.windSpeedKmh,
  });

  final String cityName;
  final double temperatureCelsius;
  final double feelsLikeCelsius;
  final WeatherType weatherType;
  final String description;
  final int humidityPercent;
  final double windSpeedKmh;

  String get tempFormatted => '${temperatureCelsius.round()}°';
  String get feelsLikeFormatted => 'Feels like ${feelsLikeCelsius.round()}°';
  String get humidityFormatted => '$humidityPercent%';
  String get windFormatted => '${windSpeedKmh.round()} km/h';

  /// A short, weather-appropriate tip (e.g. drinks, snacks, what to do).
  String get weatherTip {
    final temp = temperatureCelsius;
    // Temperature-based overrides
    if (temp <= 10) {
      return 'Cold out! Warm up with hot coffee, tea, or cocoa and some nuts.';
    }
    if (temp <= 18) {
      return 'Chilly—cozy up with a warm drink and a handful of nuts or dried fruit.';
    }
    if (temp >= 35) {
      return 'Very hot! Stay hydrated with water or cold drinks and seek shade.';
    }
    if (temp >= 28) {
      return 'Warm day—keep cool with iced tea, fresh fruit, or a cold smoothie.';
    }
    // Weather-type tips for mild temps
    switch (weatherType) {
      case WeatherType.sunny:
        return 'Lovely day! A light snack like nuts or fruit keeps you energized.';
      case WeatherType.partlyCloudy:
        return 'Nice weather—enjoy a coffee and some nuts while you’re out.';
      case WeatherType.cloudy:
        return 'Cozy vibe—grab a warm drink and some nuts.';
      case WeatherType.rainy:
        return 'Rainy day—hot chocolate, coffee, or tea with nuts hits the spot.';
      case WeatherType.snowy:
        return 'Snowy and cold—warm drinks and nuts will keep you toasty.';
      case WeatherType.stormy:
        return 'Stay indoors. Hot drinks and a good book with some nuts.';
      case WeatherType.foggy:
        return 'Misty out—a warm drink and nuts are comforting.';
    }
  }

  /// Map OpenWeatherMap condition id to our WeatherType.
  /// https://openweathermap.org/weather-conditions
  static WeatherType weatherTypeFromConditionId(int id) {
    if (id >= 200 && id < 300) return WeatherType.stormy;
    if (id >= 300 && id < 400) return WeatherType.rainy;
    if (id >= 500 && id < 600) return WeatherType.rainy;
    if (id >= 600 && id < 700) return WeatherType.snowy;
    if (id >= 700 && id < 800) {
      if (id == 701 || id == 721 || id == 741) return WeatherType.foggy;
      return WeatherType.foggy;
    }
    if (id == 800) return WeatherType.sunny;
    if (id == 801) return WeatherType.partlyCloudy;
    if (id == 802) return WeatherType.partlyCloudy;
    if (id == 803 || id == 804) return WeatherType.cloudy;
    return WeatherType.partlyCloudy;
  }
}
