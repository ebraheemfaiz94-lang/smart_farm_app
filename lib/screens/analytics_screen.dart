import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../widgets/main_drawer.dart';
import '../providers/farm_provider.dart';

class AnalyticsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Bolt: Optimized with Selector to prevent unnecessary rebuilds and redundant calculations
    return Scaffold(
      appBar: AppBar(
        title: Text("📊 التحليلات الذكية"),
        centerTitle: true,
      ),
      drawer: const MainDrawer(),
      body: Selector<FarmProvider, _AnalyticsData>(
        selector: (_, farm) => _AnalyticsData(
          history: farm.history,
          moistureHistory: farm.moistureHistory,
          weeklyForecast: farm.weeklyForecast,
          crop: farm.crop,
          stage: farm.stage,
          area: farm.area,
        ),
        builder: (context, data, _) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(12),
            child: Column(
              children: [
                // =========================
                // 🔥 KPIs
                // =========================
                Row(
                  children: [
                    expandedCard("💧 الماء", "${data.totalWater.toStringAsFixed(1)} L"),
                    expandedCard("📊 الرطوبة", "${data.avgMoisture.toStringAsFixed(1)}%"),
                  ],
                ),

                Row(
                  children: [
                    expandedCard("⚙️ الكفاءة", "${data.efficiency}%"),
                    expandedCard("📈 الاتجاه", data.trend),
                  ],
                ),

                SizedBox(height: 20),

                // =========================
                // 🤖 Insight
                // =========================
                Card(
                  color: Colors.blue.shade50,
                  child: ListTile(
                    leading: Icon(Icons.psychology, color: Colors.blue),
                    title: Text("تحليل ذكي"),
                    subtitle: Text(data.insight),
                  ),
                ),

                SizedBox(height: 20),

                // =========================
                // 📈 الرطوبة
                // =========================
                title("📈 تحليل الرطوبة"),

                Container(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      minY: 0,
                      maxY: 100,
                      lineBarsData: [
                        LineChartBarData(
                          spots: data.moistureSpots,
                          isCurved: true,
                        )
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // =========================
                // 🔮 التوقع
                // =========================
                title("🔮 التوقع الأسبوعي"),

                Container(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      lineBarsData: [
                        LineChartBarData(
                          spots: data.forecastSpots,
                          isCurved: true,
                        )
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // =========================
                // 📋 معلومات
                // =========================
                title("📋 معلومات عامة"),

                infoCard("🌱 المحصول", data.crop),
                infoCard("📊 المرحلة", data.stage),
                infoCard("📐 المساحة", "${data.area} م²"),
                infoCard("🌱 حالة التربة", data.performance),
              ],
            ),
          );
        },
      ),
    );
  }

  // ==============================
  // Widgets
  // ==============================

  Widget expandedCard(String title, String value) {
    return Expanded(
      child: Card(
        margin: EdgeInsets.all(6),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15)),
        elevation: 4,
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            children: [
              Text(title),
              SizedBox(height: 5),
              Text(value,
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Widget title(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10),
        child: Text(
          text,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget infoCard(String title, String value) {
    return Card(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15)),
      elevation: 4,
      margin: EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        title: Text(title),
        trailing: Text(
          value,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

// Bolt: Data container for Selector to keep build method clean and O(1)
class _AnalyticsData {
  final double totalWater;
  final double avgMoisture;
  final double efficiency;
  final String performance;
  final String trend;
  final String insight;
  final List<FlSpot> moistureSpots;
  final List<FlSpot> forecastSpots;
  final String crop;
  final String stage;
  final double area;

  _AnalyticsData({
    required List<Map<String, dynamic>> history,
    required List<double> moistureHistory,
    required List<double> weeklyForecast,
    required this.crop,
    required this.stage,
    required this.area,
  })  : totalWater = history.fold(0.0, (sum, item) => sum + (item["water"] ?? 0)),
        avgMoisture = moistureHistory.isNotEmpty
            ? moistureHistory.reduce((a, b) => a + b) / moistureHistory.length
            : 0,
        moistureSpots = List.generate(
          moistureHistory.length,
          (i) => FlSpot(i.toDouble(), moistureHistory[i]),
        ),
        forecastSpots = List.generate(
          weeklyForecast.length,
          (i) => FlSpot(i.toDouble(), weeklyForecast[i]),
        ),
        efficiency = _calculateEfficiency(moistureHistory),
        performance = _calculatePerformance(moistureHistory),
        trend = _calculateTrend(moistureHistory),
        insight = _calculateInsight(moistureHistory);

  static double _calculateAvg(List<double> moistureHistory) {
    return moistureHistory.isNotEmpty
        ? moistureHistory.reduce((a, b) => a + b) / moistureHistory.length
        : 0;
  }

  static double _calculateEfficiency(List<double> moistureHistory) {
    double avg = _calculateAvg(moistureHistory);
    if (avg >= 50 && avg <= 70) return 90;
    if (avg >= 40 && avg < 50) return 75;
    return 60;
  }

  static String _calculatePerformance(List<double> moistureHistory) {
    double avg = _calculateAvg(moistureHistory);
    if (avg < 40) return "⚠️ ضعيف";
    if (avg < 60) return "🟡 متوسط";
    return "🟢 ممتاز";
  }

  static String _calculateTrend(List<double> moistureHistory) {
    if (moistureHistory.length < 2) return "—";
    double last = moistureHistory.last;
    double prev = moistureHistory[moistureHistory.length - 2];
    if (last > prev) return "📈 يتحسن";
    if (last < prev) return "📉 يتدهور";
    return "➖ ثابت";
  }

  static String _calculateInsight(List<double> moistureHistory) {
    double avg = _calculateAvg(moistureHistory);
    String trend = _calculateTrend(moistureHistory);
    if (avg < 40) return "🚨 التربة جافة باستمرار، راجع نظام الري";
    if (avg > 75) return "⚠️ الري زائد، قد يسبب مشاكل جذور";
    if (trend.contains("📉")) return "📉 الرطوبة تنخفض، قد تحتاج تعديل الري";
    return "✅ النظام يعمل بكفاءة ممتازة";
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _AnalyticsData &&
          runtimeType == other.runtimeType &&
          totalWater == other.totalWater &&
          avgMoisture == other.avgMoisture &&
          efficiency == other.efficiency &&
          performance == other.performance &&
          trend == other.trend &&
          insight == other.insight &&
          crop == other.crop &&
          stage == other.stage &&
          area == other.area &&
          _listEquals(moistureSpots, other.moistureSpots) &&
          _listEquals(forecastSpots, other.forecastSpots);

  @override
  int get hashCode =>
      totalWater.hashCode ^
      avgMoisture.hashCode ^
      efficiency.hashCode ^
      performance.hashCode ^
      trend.hashCode ^
      insight.hashCode ^
      crop.hashCode ^
      stage.hashCode ^
      area.hashCode;

  bool _listEquals(List<FlSpot> a, List<FlSpot> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i].x != b[i].x || a[i].y != b[i].y) return false;
    }
    return true;
  }
}