import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/api_config.dart';

class BackendService {
  static Future<Map<String, dynamic>> analyze({
    required String crop,
    required String stage,
    required double moisture,
    required double temp,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse("${ApiConfig.backendBaseUrl}/analyze"),
            headers: ApiConfig.authHeaders,
            body: jsonEncode({
              "crop": crop,
              "stage": stage,
              "moisture": moisture,
              "temp": temp,
            }),
          )
          .timeout(ApiConfig.requestTimeout);

      if (ApiConfig.isResponseValid(response.statusCode)) {
        return jsonDecode(response.body);
      } else {
        return {"error": "Server returned ${response.statusCode}"};
      }
    } on TimeoutException {
      return {"error": "انتهت مهلة الاتصال بالسيرفر"};
    } catch (e) {
      return {"error": "Connection failed"};
    }
  }
}