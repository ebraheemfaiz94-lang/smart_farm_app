class SmartLogic {

  // ==============================
  // 🌿 Kc Values
  // ==============================
  static final Map<String, Map<String, double>> kcValues = {
    "tomato": {
      "بذور": 0.6,
      "نمو": 0.9,
      "إزهار": 1.15,
      "إنتاج": 1.05,
    },
    "wheat": {
      "بذور": 0.7,
      "نمو": 1.0,
      "إزهار": 1.15,
      "إنتاج": 0.9,
    },
    "potato": {
      "بذور": 0.5,
      "نمو": 0.8,
      "إزهار": 1.1,
      "إنتاج": 1.0,
    },
  };

  // ==============================
  // 🌡 ETo (محسن)
  // ==============================
  static double calculateETo({
    required double temp,
    required double humidity,
    required double wind,
  }) {
    return 0.0023 * (temp + 17.8) * (1 + wind * 0.1) * (1 - humidity * 0.01);
  }

  // ==============================
  // 💧 الاحتياج المائي الحقيقي
  // ==============================
  static double calculateWaterNeed({
    required String crop,
    required String stage,
    required double temp,
    required double humidity,
    required double wind,
    required double area,
    required String irrigationType,
    required String soilType,
    double? learnedWater,
  }) {
    double kc = kcValues[crop]?[stage] ?? 1.0;

    double eto = calculateETo(
      temp: temp,
      humidity: humidity,
      wind: wind,
    );

    double baseWater = kc * eto;

    // 🔥 التعلم
    double water = learnedWater ?? baseWater;

    // 🔥 تحويل إلى لتر
    double liters = water * area;

    // 🔥 كفاءة الري
    double efficiency = irrigationType == "drip" ? 0.9 : 0.7;
    liters = liters / efficiency;

    // 🔥 نوع التربة
    if (soilType == "sandy") liters *= 1.2;
    if (soilType == "clay") liters *= 0.8;

    return liters;
  }

  // ==============================
  // 🧠 القرار الذكي الحقيقي
  // ==============================
  static Map<String, dynamic> getSmartDecision({
    required String crop,
    required String stage,
    required double moisture,
    required double temp,
    required double humidity,
    required double wind,
    required double area,
    required String irrigationType,
    required String soilType,
    double? learnedWater,
  }) {

    double waterNeed = calculateWaterNeed(
      crop: crop,
      stage: stage,
      temp: temp,
      humidity: humidity,
      wind: wind,
      area: area,
      irrigationType: irrigationType,
      soilType: soilType,
      learnedWater: learnedWater,
    );

    double target = 60;

    String decision;
    String status;

    // 🔥 القرار الأساسي
    if (moisture < target - 15) {
      decision = "🚨 ري عالي";
      status = "danger";
    } else if (moisture < target) {
      decision = "💧 ري متوسط";
      status = "warning";
    } else {
      decision = "✅ لا يحتاج ري";
      status = "good";
    }

    // 🔥 تصحيح بالحساس (أهم نقطة)
    if (moisture > 70) {
      decision = "⛔️ إيقاف الري - التربة مشبعة";
      status = "over_irrigation";
    }

    return {
      "decision": decision,
      "water": waterNeed,
      "status": status,
    };
  }

  // ==============================
  // 🌿 السماد الذكي
  // ==============================
  static String getFertilizer({
    required String crop,
    required String stage,
    required double salinity,
  }) {
    double n = 30, p = 20, k = 20;

    if (salinity > 3) {
      n *= 0.7;
      k *= 1.2;
    }

    return "N:${n.toStringAsFixed(1)} P:${p.toStringAsFixed(1)} K:${k.toStringAsFixed(1)}";
  }

  // ==============================
  // ⚠️ التحذيرات الذكية
  // ==============================
  static String getWarning({
    required double moisture,
    required double temp,
    required double salinity,
  }) {
    if (moisture < 25) return "🚨 جفاف خطير";
    if (salinity > 3) return "⚠️ ملوحة مرتفعة";
    if (temp > 40) return "⚠️ حرارة عالية";

    return "✅ الوضع طبيعي";
  }
}