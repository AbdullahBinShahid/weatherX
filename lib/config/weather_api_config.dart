/// OpenWeatherMap API key.
/// For production, pass via: flutter run --dart-define=OPENWEATHER_API_KEY=yourkey
const String openWeatherMapApiKey = String.fromEnvironment(
  'OPENWEATHER_API_KEY',
  defaultValue: '9e0f234e7825e034e799c36ee8061bc0',
);

const String openWeatherMapBaseUrl = 'https://api.openweathermap.org/data/2.5';
