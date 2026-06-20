import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../utils/api_config.dart';

class WeatherService {
  static Future<Map<String, double>> getWeatherData() async {
    try {
      final url = Uri.parse(
          "https://api.open-meteo.com/v1/forecast?latitude=15.35&longitude=44.20&current=temperature_2m,relative_humidity_2m,windspeed_10m,shortwave_radiation");

      final response = await http.get(url).timeout(ApiConfig.requestTimeout);

      if (ApiConfig.isResponseValid(response.statusCode)) {
        final body = jsonDecode(response.body);
        if (body != null && body["current"] != null) {
          final data = body["current"];
          return {
            "temp": (data["temperature_2m"] ?? 0).toDouble(),
            "humidity": (data["relative_humidity_2m"] ?? 0).toDouble(),
            "wind": (data["windspeed_10m"] ?? 0).toDouble(),
            "radiation": (data["shortwave_radiation"] ?? 0).toDouble(),
          };
        }
      }
      return _defaultData();
    } on TimeoutException {
      // Security: Explicitly handle timeouts to prevent resource exhaustion
      return _defaultData();
    } catch (e) {
      return _defaultData();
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