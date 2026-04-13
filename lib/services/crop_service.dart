import 'dart:convert';
import 'package:flutter/services.dart';

class CropService {

  static Map<String, dynamic> crops = {};

  // 📥 تحميل البيانات (🔥 تم التعديل هنا)
  static Future<void> loadCrops() async {
    final String data =
        await rootBundle.loadString('assets/data/fao_full_dataset.json');

    crops = json.decode(data);
  }

  // 🌱 كل النباتات
  static List<String> getAllCrops() {
    return crops.keys.toList();
  }

  // 📊 بيانات نبات معين
  static Map<String, dynamic>? getCrop(String name) {
    return crops[name];
  }
}