import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/api_config.dart';

class PlantDiseaseService {
  static Future<Map<String, dynamic>> detectDisease(String base64Image) async {
    // Security: Validate payload size before transmission
    // Base64 encoding adds ~33% overhead, so we check accordingly
    if ((base64Image.length * 0.75) > ApiConfig.maxUploadSize) {
      return {
        "result": "❌ حجم الملف يتجاوز الحد المسموح (5MB)",
        "confidence": 0
      };
    }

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
        return {"result": "❌ خطأ في السيرفر: ${response.statusCode}", "confidence": 0};
      }
    } catch (e) {
      return {"result": "❌ فشل الاتصال", "confidence": 0};
    }
  }
}