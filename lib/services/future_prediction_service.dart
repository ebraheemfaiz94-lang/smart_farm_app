class FuturePredictionService {

  static List<Map<String, dynamic>> simulateFuture({
    required double currentMoisture,
    required double temp,
    required double water,
    required int hours,
  }) {

    List<Map<String, dynamic>> result = [];

    double moisture = currentMoisture;

    for (int i = 1; i <= hours; i++) {

      // 🔥 تأثير التبخر
      double evaporation = temp * 0.05;

      // 🔥 تأثير الري (بس أول ساعة)
      if (i == 1) {
        moisture += water * 0.1;
      }

      // 🔥 نقص طبيعي
      moisture -= evaporation;

      // حدود
      moisture = moisture.clamp(0, 100);

      result.add({
        "hour": i,
        "moisture": moisture,
        "status": moisture < 30
            ? "جفاف"
            : moisture < 50
                ? "متوسط"
                : "جيد",
      });
    }

    return result;
  }
}