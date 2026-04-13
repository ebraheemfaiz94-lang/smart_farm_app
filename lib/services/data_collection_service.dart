import 'package:firebase_database/firebase_database.dart';

class DataCollectionService {

  static final ref = FirebaseDatabase.instance.ref("dataset");

  static Future<void> saveData({
    required String crop,
    required String stage,
    required double moisture,
    required double temp,
    required String decision,
  }) async {

    await ref.push().set({
      "crop": crop,
      "stage": stage,
      "moisture": moisture,
      "temp": temp,
      "decision": decision,
      "timestamp": DateTime.now().toIso8601String(),
    });
  }
}