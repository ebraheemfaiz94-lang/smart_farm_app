import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../utils/api_config.dart';

class SensorService {
  static Future<Map<String, dynamic>> getSensors() async {
    try {
      final url = Uri.parse("${ApiConfig.sensorBaseUrl}/sensors");

      final response = await http.get(
        url,
        headers: ApiConfig.authHeaders,
      ).timeout(ApiConfig.requestTimeout);

      if (ApiConfig.isResponseValid(response.statusCode)) {
        return json.decode(response.body);
      } else {
        // Security: Log minimal info, don't leak server details
        throw Exception("Failed to load sensor data: ${response.statusCode}");
      }
    } on TimeoutException {
      // Security: Explicitly handle timeouts to prevent resource exhaustion
      return {
        "error": true,
        "message": "⚠️ انتهت مهلة الاتصال بالمستشعرات",
      };
    } catch (e) {
      // Security: Handle connection errors gracefully without leaking stack traces
      return {
        "error": true,
        "message": "⚠️ فشل في جلب بيانات المستشعرات",
      };
    }
  }
}