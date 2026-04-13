import 'dart:convert';
import 'package:http/http.dart' as http;

class SensorService {

  static Future<Map<String, dynamic>> getSensors() async {

    final url = Uri.parse("http://10.0.2.2:8002/sensors");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Failed to load sensor data");
    }
  }
}