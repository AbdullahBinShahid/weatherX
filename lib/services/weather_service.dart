import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/weather_api_config.dart';
import '../models/weather_data.dart';

class WeatherServiceException implements Exception {
  WeatherServiceException(this.message);
  final String message;
  @override
  String toString() => message;
}

class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Fetches current weather for a city by name (e.g. "Karachi").
  /// Temperature is returned in Celsius.
  Future<WeatherData> getCurrentWeather(String cityName) async {
    final uri = Uri.parse(
      '$openWeatherMapBaseUrl/weather'
      '?q=${Uri.encodeComponent(cityName)}'
      '&appid=$openWeatherMapApiKey'
      '&units=metric',
    );

    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      final body = response.body;
      if (response.statusCode == 401) {
        throw WeatherServiceException('Invalid API key. Check your OpenWeatherMap key.');
      }
      if (response.statusCode == 404) {
        throw WeatherServiceException('City not found: $cityName');
      }
      try {
        final json = jsonDecode(body) as Map<String, dynamic>;
        final msg = json['message'] as String? ?? body;
        throw WeatherServiceException('Weather API error: $msg');
      } catch (e) {
        if (e is WeatherServiceException) rethrow;
        throw WeatherServiceException('Weather API error: ${response.statusCode}');
      }
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return _parseWeatherResponse(json, cityName);
  }

  WeatherData _parseWeatherResponse(Map<String, dynamic> json, String cityName) {
    final main = json['main'] as Map<String, dynamic>? ?? {};
    final weatherList = json['weather'] as List<dynamic>?;
    final weather = (weatherList != null && weatherList.isNotEmpty)
        ? weatherList.first as Map<String, dynamic>
        : <String, dynamic>{};
    final wind = json['wind'] as Map<String, dynamic>? ?? {};

    final temp = (main['temp'] as num?)?.toDouble() ?? 0.0;
    final feelsLike = (main['feels_like'] as num?)?.toDouble() ?? temp;
    final humidity = (main['humidity'] as num?)?.toInt() ?? 0;
    final windSpeedMs = (wind['speed'] as num?)?.toDouble() ?? 0.0;
    final windSpeedKmh = windSpeedMs * 3.6;

    final conditionId = (weather['id'] as num?)?.toInt() ?? 800;
    final description = (weather['description'] as String?) ?? '';

    final name = (json['name'] as String?) ?? cityName;

    return WeatherData(
      cityName: name,
      temperatureCelsius: temp,
      feelsLikeCelsius: feelsLike,
      weatherType: WeatherData.weatherTypeFromConditionId(conditionId),
      description: description,
      humidityPercent: humidity,
      windSpeedKmh: windSpeedKmh,
    );
  }
}
