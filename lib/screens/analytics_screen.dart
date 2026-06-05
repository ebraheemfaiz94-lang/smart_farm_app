import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../widgets/main_drawer.dart';
import '../providers/farm_provider.dart';

class AnalyticsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("📊 التحليلات الذكية"),
        centerTitle: true,
      ),
      drawer: MainDrawer(),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            // =========================
            // 🔥 KPIs (Optimized with Selector and data container)
            // =========================
            Selector<FarmProvider, _AnalyticsMetrics>(
              selector: (_, farm) => _AnalyticsMetrics(
                history: farm.history,
                moistureHistory: farm.moistureHistory,
              ),
              builder: (context, metrics, _) {
                return Column(
                  children: [
                    Row(
                      children: [
                        expandedCard(
                            "💧 الماء", "${metrics.totalWater.toStringAsFixed(1)} L"),
                        expandedCard(
                            "📊 الرطوبة", "${metrics.avgMoisture.toStringAsFixed(1)}%"),
                      ],
                    ),
                    Row(
                      children: [
                        expandedCard("⚙️ الكفاءة", "${metrics.efficiency}%"),
                        expandedCard("📈 الاتجاه", metrics.trend),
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
                        subtitle: Text(metrics.insight),
                      ),
                    ),
                  ],
                );
              },
            ),

            SizedBox(height: 20),

            // =========================
            // 📈 الرطوبة
            // =========================
            title("📈 تحليل الرطوبة"),
            Selector<FarmProvider, List<double>>(
              selector: (_, farm) => farm.moistureHistory,
              builder: (context, moistureHistory, _) {
                return Container(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      minY: 0,
                      maxY: 100,
                      lineBarsData: [
                        LineChartBarData(
                          spots: List.generate(
                            moistureHistory.length,
                            (i) => FlSpot(i.toDouble(), moistureHistory[i]),
                          ),
                          isCurved: true,
                        )
                      ],
                    ),
                  ),
                );
              },
            ),

            SizedBox(height: 20),

            // =========================
            // 🔮 التوقع
            // =========================
            title("🔮 التوقع الأسبوعي"),
            Selector<FarmProvider, List<double>>(
              selector: (_, farm) => farm.weeklyForecast,
              builder: (context, weeklyForecast, _) {
                return Container(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      lineBarsData: [
                        LineChartBarData(
                          spots: List.generate(
                            weeklyForecast.length,
                            (i) => FlSpot(i.toDouble(), weeklyForecast[i]),
                          ),
                          isCurved: true,
                        )
                      ],
                    ),
                  ),
                );
              },
            ),

            SizedBox(height: 20),

            // =========================
            // 📋 معلومات
            // =========================
            title("📋 معلومات عامة"),
            Selector<FarmProvider, _GeneralInfo>(
              selector: (_, farm) => _GeneralInfo(
                crop: farm.crop,
                stage: farm.stage,
                area: farm.area,
                moistureHistory: farm.moistureHistory,
              ),
              builder: (context, info, _) {
                return Column(
                  children: [
                    infoCard("🌱 المحصول", info.crop),
                    infoCard("📊 المرحلة", info.stage),
                    infoCard("📐 المساحة", "${info.area} م²"),
                    infoCard("🌱 حالة التربة", info.performance),
                  ],
                );
              },
            ),
          ],
        ),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 4,
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            children: [
              Text(title),
              SizedBox(height: 5),
              Text(value,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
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

// Bolt: Move O(N) calculations out of build method into data containers for Selector
class _AnalyticsMetrics {
  final double totalWater;
  final double avgMoisture;
  final double efficiency;
  final String trend;
  final String insight;

  _AnalyticsMetrics({
    required List<Map<String, dynamic>> history,
    required List<double> moistureHistory,
  })  : totalWater = history.fold(0.0, (sum, item) => sum + (item["water"] ?? 0)),
        avgMoisture = moistureHistory.isNotEmpty
            ? moistureHistory.reduce((a, b) => a + b) / moistureHistory.length
            : 0,
        efficiency = _calcEfficiency(moistureHistory),
        trend = _calcTrend(moistureHistory),
        insight = _calcInsight(moistureHistory);

  static double _calcEfficiency(List<double> moistureHistory) {
    if (moistureHistory.isEmpty) return 0;
    double avg = moistureHistory.reduce((a, b) => a + b) / moistureHistory.length;
    if (avg >= 50 && avg <= 70) return 90;
    if (avg >= 40 && avg < 50) return 75;
    return 60;
  }

  static String _calcTrend(List<double> moistureHistory) {
    if (moistureHistory.length < 2) return "—";
    double last = moistureHistory.last;
    double prev = moistureHistory[moistureHistory.length - 2];
    if (last > prev) return "📈 يتحسن";
    if (last < prev) return "📉 يتدهور";
    return "➖ ثابت";
  }

  static String _calcInsight(List<double> moistureHistory) {
    if (moistureHistory.isEmpty) return "✅ النظام يعمل بكفاءة ممتازة";
    double avg = moistureHistory.reduce((a, b) => a + b) / moistureHistory.length;
    String trend = _calcTrend(moistureHistory);

    if (avg < 40) return "🚨 التربة جافة باستمرار، راجع نظام الري";
    if (avg > 75) return "⚠️ الري زائد، قد يسبب مشاكل جذور";
    if (trend.contains("📉")) return "📉 الرطوبة تنخفض، قد تحتاج تعديل الري";
    return "✅ النظام يعمل بكفاءة ممتازة";
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _AnalyticsMetrics &&
          runtimeType == other.runtimeType &&
          totalWater == other.totalWater &&
          avgMoisture == other.avgMoisture &&
          efficiency == other.efficiency &&
          trend == other.trend &&
          insight == other.insight;

  @override
  int get hashCode =>
      totalWater.hashCode ^
      avgMoisture.hashCode ^
      efficiency.hashCode ^
      trend.hashCode ^
      insight.hashCode;
}

class _GeneralInfo {
  final String crop;
  final String stage;
  final double area;
  final String performance;

  _GeneralInfo({
    required this.crop,
    required this.stage,
    required this.area,
    required List<double> moistureHistory,
  }) : performance = _calcPerformance(moistureHistory);

  static String _calcPerformance(List<double> moistureHistory) {
    if (moistureHistory.isEmpty) return "—";
    double avg = moistureHistory.reduce((a, b) => a + b) / moistureHistory.length;
    if (avg < 40) return "⚠️ ضعيف";
    if (avg < 60) return "🟡 متوسط";
    return "🟢 ممتاز";
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _GeneralInfo &&
          runtimeType == other.runtimeType &&
          crop == other.crop &&
          stage == other.stage &&
          area == other.area &&
          performance == other.performance;

  @override
  int get hashCode => crop.hashCode ^ stage.hashCode ^ area.hashCode ^ performance.hashCode;
}
