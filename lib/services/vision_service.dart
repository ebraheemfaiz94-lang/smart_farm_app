import 'dart:io';
import 'package:http/http.dart' as http;
import '../utils/api_config.dart';

class VisionService {
  static Future<String> analyzeImage(File image) async {
    try {
      // Security: Validate file size before upload to prevent DoS (Limit: 5MB)
      final int fileSize = await image.length();
      if (fileSize > 5 * 1024 * 1024) {
        return "❌ حجم الملف كبير جداً (الحد الأقصى 5 ميجابايت)";
      }

      var request = http.MultipartRequest(
        'POST',
        Uri.parse("${ApiConfig.visionBaseUrl}/analyze"),
      );

      // Add auth headers
      request.headers.addAll(ApiConfig.authHeaders);

      request.files.add(
        await http.MultipartFile.fromPath('file', image.path),
      );

      // Security: Add timeout to prevent resource exhaustion from hanging connections
      var response = await request.send().timeout(
            const Duration(seconds: 30),
          );

      if (ApiConfig.isResponseValid(response.statusCode)) {
        final res = await response.stream.bytesToString();
        return res;
      } else {
        return "❌ خطأ في السيرفر: ${response.statusCode}";
      }
    } catch (e) {
      return "❌ فشل الاتصال بالسيرفر";
    }
  }
}