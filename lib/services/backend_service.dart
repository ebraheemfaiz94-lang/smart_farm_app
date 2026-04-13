import 'dart:convert';
import 'package:http/http.dart' as http;

class BackendService {

  static Future<Map<String, dynamic>> analyze({
    required String crop,
    required String stage,
    required double moisture,
    required double temp,
  }) async {

    final response = await http.post(
      Uri.parse("http://10.0.2.2:8000/analyze"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "crop": crop,
        "stage": stage,
        "moisture": moisture,
        "temp": temp,
      }),
    );

    return jsonDecode(response.body);
  }
}