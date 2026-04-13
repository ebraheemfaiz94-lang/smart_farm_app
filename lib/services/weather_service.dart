import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {

  static Future<Map<String, double>> getWeatherData() async {

    final url = Uri.parse(
      "https://api.open-meteo.com/v1/forecast?latitude=15.35&longitude=44.20&current=temperature_2m,relative_humidity_2m,windspeed_10m,shortwave_radiation"
    );

    final response = await http.get(url);
    final data = jsonDecode(response.body)["current"];

    return {
      "temp": (data["temperature_2m"] ?? 0).toDouble(),
      "humidity": (data["relative_humidity_2m"] ?? 0).toDouble(),
      "wind": (data["windspeed_10m"] ?? 0).toDouble(),
      "radiation": (data["shortwave_radiation"] ?? 0).toDouble(),
    };
  }
}