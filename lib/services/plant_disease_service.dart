import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../utils/api_config.dart';

class PlantDiseaseService {
  static Future<Map<String, dynamic>> detectDisease(String base64Image) async {
    try {
      final response = await http
          .post(
            Uri.parse("${ApiConfig.plantDiseaseBaseUrl}/analyze"),
            headers: ApiConfig.authHeaders,
            body: jsonEncode({"image": base64Image}),
          )
          .timeout(ApiConfig.requestTimeout);

      if (ApiConfig.isResponseValid(response.statusCode)) {
        // 🔥🔥🔥 حل مشكلة العربي هنا
        final decoded = utf8.decode(response.bodyBytes);
        return jsonDecode(decoded);
      } else {
        return {
          "result": "❌ خطأ في السيرفر: ${response.statusCode}",
          "confidence": 0
        };
      }
    } on TimeoutException {
      return {"result": "⏱️ انتهى وقت محاولة التحليل", "confidence": 0};
    } catch (e) {
      return {"result": "❌ فشل الاتصال", "confidence": 0};
    }
  }
}