import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../utils/api_config.dart';

class PlantDiseaseService {
  static Future<Map<String, dynamic>> detectDisease(String base64Image) async {
    try {
      // Security: Basic check for base64 payload size
      // (base64 is ~33% larger than raw data, so we multiply by 0.75 for a rough estimate)
      if (base64Image.length * 0.75 > ApiConfig.maxUploadSize) {
        return {"result": "❌ حجم الصورة يتجاوز الحد المسموح", "confidence": 0};
      }

      final response = await http.post(
        Uri.parse("${ApiConfig.plantDiseaseBaseUrl}/analyze"),
        headers: ApiConfig.authHeaders,
        body: jsonEncode({"image": base64Image}),
      ).timeout(ApiConfig.requestTimeout);

      if (ApiConfig.isResponseValid(response.statusCode)) {
        // 🔥🔥🔥 حل مشكلة العربي هنا
        final decoded = utf8.decode(response.bodyBytes);
        return jsonDecode(decoded);
      } else {
        return {"result": "❌ خطأ في السيرفر: ${response.statusCode}", "confidence": 0};
      }
    } on TimeoutException catch (_) {
      return {"result": "❌ انتهت مهلة الاتصال", "confidence": 0};
    } catch (e) {
      return {"result": "❌ فشل الاتصال", "confidence": 0};
    }
  }
}