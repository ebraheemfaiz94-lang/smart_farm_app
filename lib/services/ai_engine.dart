import 'dart:math';
import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../utils/api_config.dart';

class AIEngine {

  // =========================
  // 🔮 توقع الرطوبة (محسن جداً)
  // =========================
  static double predictMoisture(List<double> history) {
    if (history.length < 3) {
      return history.isNotEmpty ? history.last : 50;
    }

    double trendSum = 0;
    int count = 0;

    for (int i = history.length - 4; i < history.length - 1; i++) {
      if (i >= 0) {
        trendSum += history[i + 1] - history[i];
        count++;
      }
    }

    double avgTrend = count > 0 ? trendSum / count : 0;

    double predicted = history.last + avgTrend;

    return predicted.clamp(0, 100);
  }

  // =========================
  // 📊 توقع أسبوعي (واقعي)
  // =========================
  static List<double> weeklyForecast(List<double> history) {
    List<double> forecast = [];

    double current = history.isNotEmpty ? history.last : 50;

    for (int i = 0; i < 7; i++) {

      double decay = 1.2 + (i * 0.6);

      current -= decay;

      forecast.add(current.clamp(0, 100));
    }

    return forecast;
  }

  // =========================
  // 🧠 تحليل الاتجاه (🔥 مهم جداً)
  // =========================
  static String analyzeTrend(List<double> history) {
    if (history.length < 2) return "غير معروف";

    double last = history.last;
    double prev = history[history.length - 2];

    if (last < prev) return "📉 ينخفض";
    if (last > prev) return "📈 يرتفع";

    return "➖ ثابت";
  }

  // =========================
  // 🧠 قرار AI متقدم (Hybrid Support)
  // =========================
  static String advancedDecision({
    required double moisture,
    required double predicted,
    required double temp,
    required List<double> history,
  }) {

    String trend = analyzeTrend(history);

    // 🔥 خطر قادم
    if (predicted < 30) return "🚨 ري استباقي";

    // 🔥 انخفاض سريع
    if (trend == "📉 ينخفض" && moisture < 45) {
      return "⚡️ ري قريب جداً";
    }

    // 🔥 حرارة عالية
    if (temp > 35 && moisture < 50) {
      return "🔥 ري ضروري";
    }

    // 🔥 حالة عادية
    if (moisture < 40) {
      return "💧 ري قريب";
    }

    return "✅ مستقر";
  }

  // =========================
  // ⏱️ توقيت الري القادم (ذكي)
  // =========================
  static String predictNextIrrigation({
    required double moisture,
    required double predicted,
  }) {

    if (predicted < 25) return "الآن فوراً";
    if (predicted < 40) return "خلال ساعة";
    if (moisture < 50) return "خلال 2-3 ساعات";

    return "لاحقاً";
  }

  // =========================
  // 🌱 AI Crop Prediction
  // =========================
  static Future<String> predictCrop({
    required double moisture,
    required double temp,
  }) async {
    try {
      final url = Uri.parse(ApiConfig.aiPredictUrl);

      final response = await http
          .post(
            url,
            headers: ApiConfig.authHeaders,
            body: jsonEncode({
              "N": 90,
              "P": 40,
              "K": 40,
              "temperature": temp,
              "humidity": moisture,
              "ph": 6.5,
              "rainfall": 50,
            }),
          )
          .timeout(ApiConfig.requestTimeout);

      if (ApiConfig.isResponseValid(response.statusCode)) {
        final data = jsonDecode(response.body);
        return data["prediction"] ?? "غير معروف";
      } else {
        return "خطأ في السيرفر";
      }
    } on TimeoutException {
      return "انتهى وقت المحاولة";
    } catch (e) {
      return "فشل الاتصال";
    }
  }

  // =========================
  // 🔥 FAO Penman-Monteith
  // =========================
  static double saturationVaporPressure(double temp) {
    return 0.6108 * exp((17.27 * temp) / (temp + 237.3));
  }

  static double slopeVaporPressureCurve(double temp) {
    double es = saturationVaporPressure(temp);
    return (4098 * es) / pow((temp + 237.3), 2);
  }

  static double atmosphericPressure(double altitude) {
    return 101.3 * pow((293 - 0.0065 * altitude) / 293, 5.26);
  }

  static double psychrometricConstant(double pressure) {
    return 0.000665 * pressure;
  }

  static double calculateET0({
    required double temp,
    required double humidity,
    required double wind,
    required double radiation,
    double altitude = 0,
  }) {
    double es = saturationVaporPressure(temp);
    double ea = es * (humidity / 100);

    double delta = slopeVaporPressureCurve(temp);
    double pressure = atmosphericPressure(altitude);
    double gamma = psychrometricConstant(pressure);

    double Rn = radiation * 0.0864;
    double G = 0;

    double numerator =
        (0.408 * delta * (Rn - G)) +
        (gamma * (900 / (temp + 273)) * wind * (es - ea));

    double denominator =
        delta + gamma * (1 + 0.34 * wind);

    return numerator / denominator;
  }
}