import 'dart:convert';
import 'package:http/http.dart' as http;

class PlantDiseaseService {

  // 🔥 للويب استخدم localhost
  static const String baseUrl = "http://localhost:8000";

  static Future<Map<String, dynamic>> detectDisease(String base64Image) async {

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/analyze"),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "image": base64Image
        }),
      );

      if (response.statusCode == 200) {

        // 🔥🔥🔥 حل مشكلة العربي هنا
        final decoded = utf8.decode(response.bodyBytes);

        return jsonDecode(decoded);

      } else {
        return {
          "result": "❌ خطأ في السيرفر",
          "confidence": 0
        };
      }

    } catch (e) {
      return {
        "result": "❌ فشل الاتصال",
        "confidence": 0
      };
    }
  }
}