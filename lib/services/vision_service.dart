import 'dart:io';
import 'package:http/http.dart' as http;

class VisionService {

  static Future<String> analyzeImage(File image) async {

    var request = http.MultipartRequest(
      'POST',
      Uri.parse("http://127.0.0.1:8002/analyze"),
    );

    request.files.add(
      await http.MultipartFile.fromPath('file', image.path),
    );

    var response = await request.send();

    if (response.statusCode == 200) {
      final res = await response.stream.bytesToString();
      return res;
    } else {
      return "❌ فشل الاتصال بالسيرفر";
    }
  }
}