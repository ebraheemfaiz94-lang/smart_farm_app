import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../utils/api_config.dart';

class VisionService {
  static Future<String> analyzeImage(File image) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse("${ApiConfig.visionBaseUrl}/analyze"),
      );

      // Add auth headers
      request.headers.addAll(ApiConfig.authHeaders);

      // Security: Validate file size before processing
      if (await image.length() > ApiConfig.maxUploadSize) {
        return "❌ حجم الملف يتجاوز الحد المسموح (5MB)";
      }

      request.files.add(
        await http.MultipartFile.fromPath('file', image.path),
      );

      var response = await request.send().timeout(ApiConfig.requestTimeout);

      if (ApiConfig.isResponseValid(response.statusCode)) {
        final res = await response.stream.bytesToString();
        return res;
      } else {
        return "❌ خطأ في السيرفر: ${response.statusCode}";
      }
    } on TimeoutException catch (_) {
      return "❌ انتهت مهلة الاتصال";
    } catch (e) {
      return "❌ فشل الاتصال بالسيرفر";
    }
  }
}