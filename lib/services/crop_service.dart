import 'dart:convert';
import 'package:flutter/services.dart';

class CropService {

  static Map<String, dynamic> crops = {};
  static List<String>? _cachedCropNames;

  // 📥 تحميل البيانات (🔥 تم التعديل هنا)
  static Future<void> loadCrops() async {
    final String data =
        await rootBundle.loadString('assets/data/fao_full_dataset.json');

    crops = json.decode(data);
    _cachedCropNames = null; // Invalidate cache on reload
  }

  // 🌱 كل النباتات
  static List<String> getAllCrops() {
    // Bolt: Cache the list of crops to avoid repeated O(N) keys.toList() operations
    _cachedCropNames ??= crops.keys.toList();
    return _cachedCropNames!;
  }

  // 📊 بيانات نبات معين
  static Map<String, dynamic>? getCrop(String name) {
    return crops[name];
  }
}