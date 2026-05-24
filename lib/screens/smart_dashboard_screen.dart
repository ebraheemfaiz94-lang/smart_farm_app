import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../widgets/main_drawer.dart';
import '../providers/farm_provider.dart';

class SmartDashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Bolt: Optimized with Selector to minimize rebuilds
    return Scaffold(
      appBar: AppBar(
        title: Text("🧠 Smart Dashboard"),
        centerTitle: true,
      ),
      drawer: MainDrawer(),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.all(12),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [
                  // 🔥 KPIs
                  Selector<FarmProvider, _KPIData>(
                    selector: (_, farm) => _KPIData(
                      history: farm.history,
                      moistureHistory: farm.moistureHistory,
                      irrigationType: farm.irrigationType,
                    ),
                    builder: (context, data, _) {
                      return Column(
                        children: [
                          Row(
                            children: [
                              expandedCard(
                                  "💧 الماء", "${data.totalWater.toStringAsFixed(1)} L"),
                              expandedCard(
                                  "📊 الرطوبة", "${data.avgMoisture.toStringAsFixed(1)}%"),
                            ],
                          ),
                          Row(
                            children: [
                              expandedCard("🤖 القرارات", "${data.decisions}"),
                              expandedCard("⚙️ الكفاءة", "${data.efficiency}%"),
                            ],
                          ),
                        ],
                      );
                    },
                  ),

                  SizedBox(height: 20),

                  // 🔥 التعلم (جديد)
                  title("🧠 حالة التعلم"),
                  Selector<FarmProvider, _LearningData>(
                    selector: (_, farm) => _LearningData(history: farm.history),
                    builder: (context, data, _) {
                      return Column(
                        children: [
                          infoCard("📊 AI Decisions", "${data.aiDecisions}"),
                          infoCard("⚙️ System Decisions", "${data.systemDecisions}"),
                          infoCard("📈 حالة التعلم", data.learningState),
                        ],
                      );
                    },
                  ),

                  SizedBox(height: 20),

                  // 🔥 تحليل ذكي
                  title("📊 التحليل الذكي"),
                  Selector<FarmProvider, _AnalysisData>(
                    selector: (_, farm) => _AnalysisData(
                      history: farm.history,
                      moistureHistory: farm.moistureHistory,
                    ),
                    builder: (context, data, _) {
                      return Column(
                        children: [
                          infoCard("📈 الأداء", data.performance),
                          infoCard("📉 الاتجاه", data.trend),
                          infoCard("⚠️ جفاف متكرر", "${data.dryCount} مرات"),
                        ],
                      );
                    },
                  ),

                  SizedBox(height: 20),

                  // 📊 رسم الرطوبة
                  title("📊 تحليل الرطوبة"),
                  Selector<FarmProvider, List<double>>(
                    selector: (_, farm) => farm.moistureHistory,
                    builder: (context, moistureHistory, _) {
                      return Container(
                        height: 200,
                        child: LineChart(
                          LineChartData(
                            minY: 0,
                            maxY: 100,
                            gridData: FlGridData(show: true),
                            borderData: FlBorderData(show: true),
                            titlesData: FlTitlesData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: List.generate(
                                  moistureHistory.length,
                                  (i) => FlSpot(i.toDouble(), moistureHistory[i]),
                                ),
                                isCurved: true,
                                barWidth: 3,
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  SizedBox(height: 20),

                  // 🔮 توقع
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

                  // 📜 السجل (محسن)
                  title("📜 سجل القرارات"),
                ],
              ),
            ),
          ),
          Selector<FarmProvider, List<Map<String, dynamic>>>(
            selector: (_, farm) => farm.history,
            builder: (context, history, _) {
              // Bolt: Optimized with direct index-based reverse access to avoid O(N) allocation
              return SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = history[history.length - 1 - index];
                      return Card(
                        child: ListTile(
                          title: Text("🚿 ${item["decision"]}"),
                          subtitle: Text(
                              "💧 ${item["water"].toStringAsFixed(1)} L | 🌡 ${item["temp"]}°"),
                          trailing: Text(
                            item["source"] ?? "",
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      );
                    },
                    childCount: history.length,
                  ),
                ),
              );
            },
          ),
          SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }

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
                  style: TextStyle(fontWeight: FontWeight.bold)),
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
          style:
              TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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

// Bolt: Data containers for Selector to keep build method clean and optimized

class _KPIData {
  final double totalWater;
  final double avgMoisture;
  final int decisions;
  final double efficiency;

  _KPIData({
    required List<Map<String, dynamic>> history,
    required List<double> moistureHistory,
    required String irrigationType,
  })  : totalWater = history.fold(0.0, (sum, item) => sum + (item["water"] ?? 0)),
        avgMoisture = moistureHistory.isNotEmpty
            ? moistureHistory.reduce((a, b) => a + b) / moistureHistory.length
            : 0,
        decisions = history.length,
        efficiency = irrigationType == "drip" ? 90 : 70;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _KPIData &&
          runtimeType == other.runtimeType &&
          totalWater == other.totalWater &&
          avgMoisture == other.avgMoisture &&
          decisions == other.decisions &&
          efficiency == other.efficiency;

  @override
  int get hashCode =>
      totalWater.hashCode ^ avgMoisture.hashCode ^ decisions.hashCode ^ efficiency.hashCode;
}

class _LearningData {
  final int aiDecisions;
  final int systemDecisions;
  final String learningState;

  _LearningData({required List<Map<String, dynamic>> history})
      : aiDecisions = history.where((e) => e["source"] == "hybrid_ai").length,
        systemDecisions = history.where((e) => e["source"] == "orchestrator").length,
        learningState = history.where((e) => e["source"] == "orchestrator").length >
                history.where((e) => e["source"] == "hybrid_ai").length
            ? "🧠 النظام أصبح ذكي ويعتمد على نفسه"
            : "🤖 النظام مازال في مرحلة التعلم";

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _LearningData &&
          runtimeType == other.runtimeType &&
          aiDecisions == other.aiDecisions &&
          systemDecisions == other.systemDecisions &&
          learningState == other.learningState;

  @override
  int get hashCode => aiDecisions.hashCode ^ systemDecisions.hashCode ^ learningState.hashCode;
}

class _AnalysisData {
  final String performance;
  final String trend;
  final int dryCount;

  _AnalysisData({
    required List<Map<String, dynamic>> history,
    required List<double> moistureHistory,
  })  : dryCount = history.where((e) => (e["moisture"] ?? 0) < 30).length,
        performance = _calcPerformance(moistureHistory),
        trend = _calcTrend(moistureHistory);

  static String _calcPerformance(List<double> moistureHistory) {
    if (moistureHistory.isEmpty) return "—";
    double avg = moistureHistory.reduce((a, b) => a + b) / moistureHistory.length;
    if (avg < 40) return "⚠️ ضعيف";
    if (avg < 60) return "🟡 متوسط";
    return "🟢 ممتاز";
  }

  static String _calcTrend(List<double> moistureHistory) {
    if (moistureHistory.length < 2) return "—";
    double last = moistureHistory.last;
    double prev = moistureHistory[moistureHistory.length - 2];
    if (last > prev) return "📈 يتحسن";
    if (last < prev) return "📉 يتدهور";
    return "➖ ثابت";
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _AnalysisData &&
          runtimeType == other.runtimeType &&
          performance == other.performance &&
          trend == other.trend &&
          dryCount == other.dryCount;

  @override
  int get hashCode => performance.hashCode ^ trend.hashCode ^ dryCount.hashCode;
}