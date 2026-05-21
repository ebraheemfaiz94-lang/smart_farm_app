import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/api_config.dart';

class WeatherService {
  // Bolt: Cache to prevent redundant network calls (called every 8s in HomeScreen)
  static Map<String, double>? _cachedData;
  static DateTime? _lastFetchTime;
  static const Duration _cacheDuration = Duration(minutes: 5);

  static Future<Map<String, double>> getWeatherData() async {
    // Bolt: Return cached data if available and fresh (less than 5 mins old)
    if (_cachedData != null && _lastFetchTime != null) {
      if (DateTime.now().difference(_lastFetchTime!) < _cacheDuration) {
        return _cachedData!;
      }
    }

    try {
      final url = Uri.parse(
          "https://api.open-meteo.com/v1/forecast?latitude=15.35&longitude=44.20&current=temperature_2m,relative_humidity_2m,windspeed_10m,shortwave_radiation");

      final response = await http.get(url).timeout(ApiConfig.requestTimeout);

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

          // Bolt: Update cache
          _cachedData = result;
          _lastFetchTime = DateTime.now();

          return result;
        }
      }
      return _cachedData ?? _defaultData();
    } catch (e) {
      return _cachedData ?? _defaultData();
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