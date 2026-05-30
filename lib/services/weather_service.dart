import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/api_config.dart';

class WeatherService {
  // Bolt: Cache weather data to reduce redundant network requests.
  // Weather data typically doesn't change significantly every few seconds.
  static Map<String, double>? _cache;
  static DateTime? _lastFetch;
  static const Duration _cacheDuration = Duration(minutes: 5);

  static Future<Map<String, double>> getWeatherData() async {
    // Bolt: Return cached data if it's still fresh (less than 5 minutes old)
    if (_cache != null &&
        _lastFetch != null &&
        DateTime.now().difference(_lastFetch!) < _cacheDuration) {
      return _cache!;
    }

    try {
      final url = Uri.parse(
          "https://api.open-meteo.com/v1/forecast?latitude=15.35&longitude=44.20&current=temperature_2m,relative_humidity_2m,windspeed_10m,shortwave_radiation");

      // Bolt: Added timeout to prevent hung requests in poor network conditions.
      final response = await http.get(url).timeout(const Duration(seconds: 30));

      if (ApiConfig.isResponseValid(response.statusCode)) {
        final body = jsonDecode(response.body);
        if (body != null && body["current"] != null) {
          final data = body["current"];
          final Map<String, double> result = {
            "temp": (data["temperature_2m"] ?? 0).toDouble(),
            "humidity": (data["relative_humidity_2m"] ?? 0).toDouble(),
            "wind": (data["windspeed_10m"] ?? 0).toDouble(),
            "radiation": (data["shortwave_radiation"] ?? 0).toDouble(),
          };

          // Bolt: Update cache on successful fetch
          _cache = result;
          _lastFetch = DateTime.now();

          return result;
        }
      }

      // Fallback to cache if available, otherwise default
      return _cache ?? _defaultData();
    } catch (e) {
      // Fallback to cache if available, otherwise default
      return _cache ?? _defaultData();
    }
  }

  static Map<String, double> _defaultData() {
    return {
      "temp": 25.0,
      "humidity": 50.0,
      "wind": 5.0,
      "radiation": 200.0,
    };
  }
}
