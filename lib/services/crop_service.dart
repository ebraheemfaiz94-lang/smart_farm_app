import 'dart:convert';
import 'package:flutter/services.dart';

class CropService {

  static Map<String, dynamic> crops = {};
  static List<String> _cachedCropList = [];

  // 📥 تحميل البيانات (🔥 تم التعديل هنا)
  static Future<void> loadCrops() async {
    final String data =
        await rootBundle.loadString('assets/data/fao_full_dataset.json');

    crops = json.decode(data);
    // Bolt: Cache the list to avoid O(N) list creation on every call to getAllCrops
    _cachedCropList = crops.keys.toList();
  }

  // 🌱 كل النباتات
  static List<String> getAllCrops() {
    return _cachedCropList;
  }

  // 📊 بيانات نبات معين
  static Map<String, dynamic>? getCrop(String name) {
    return crops[name];
  }
}