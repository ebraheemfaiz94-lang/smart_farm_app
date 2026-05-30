import 'dart:io';
import 'package:http/http.dart' as http;
import '../utils/api_config.dart';

class VisionService {
  static Future<String> analyzeImage(File image) async {
    try {
      // Security: Validate file size before upload
      final int size = await image.length();
      if (size > ApiConfig.maxUploadSize) {
        return "❌ حجم الملف يتجاوز الحد المسموح (5 ميجابايت)";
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

      // Security: Use timeout for stream-based requests
      var response = await request.send().timeout(ApiConfig.requestTimeout);

      if (ApiConfig.isResponseValid(response.statusCode)) {
        final res = await response.stream.bytesToString();
        return res;
      } else {
        return "❌ خطأ في السيرفر: ${response.statusCode}";
      }
    } catch (e) {
      return "❌ فشل الاتصال بالسيرفر أو انتهت المهلة";
    }
  }
}