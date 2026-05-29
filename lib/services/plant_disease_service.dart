import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/api_config.dart';

class PlantDiseaseService {
  static Future<Map<String, dynamic>> detectDisease(String base64Image) async {
    try {
      // Security: Basic check for base64 payload size (approximate)
      // Base64 is ~1.37x the original size.
      if (base64Image.length > ApiConfig.maxUploadSize * 1.37) {
        return {
          "result": "❌ حجم الصورة كبير جداً",
          "confidence": 0,
        };
      }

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