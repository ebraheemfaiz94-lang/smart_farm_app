import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../widgets/main_drawer.dart';
import '../providers/farm_provider.dart';

class SmartDashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {

    final farm = Provider.of<FarmProvider>(context);

    // =========================
    // 📊 الحسابات
    // =========================
    double totalWater = 0;
    for (var item in farm.history) {
      totalWater += (item["water"] ?? 0);
    }

    double avgMoisture = farm.moistureHistory.isNotEmpty
        ? farm.moistureHistory.reduce((a, b) => a + b) /
            farm.moistureHistory.length
        : 0;

    int decisions = farm.history.length;

    double efficiency = farm.irrigationType == "drip" ? 90 : 70;

    // =========================
    // 🧠 تحليل الأداء
    // =========================
    String performance;
    if (avgMoisture < 40) {
      performance = "⚠️ ضعيف";
    } else if (avgMoisture < 60) {
      performance = "🟡 متوسط";
    } else {
      performance = "🟢 ممتاز";
    }

    // =========================
    // ⚠️ تحليل المشاكل
    // =========================
    int dryCount =
        farm.history.where((e) => (e["moisture"] ?? 0) < 30).length;

    // =========================
    // 📈 الاتجاه
    // =========================
    String trend = "—";
    if (farm.moistureHistory.length >= 2) {
      double last = farm.moistureHistory.last;
      double prev = farm.moistureHistory[farm.moistureHistory.length - 2];

      if (last > prev) trend = "📈 يتحسن";
      else if (last < prev) trend = "📉 يتدهور";
      else trend = "➖ ثابت";
    }

    // =========================
    // 🔥 تحليل التعلم (جديد)
    // =========================
    int aiDecisions =
        farm.history.where((e) => e["source"] == "hybrid_ai").length;

    int systemDecisions =
        farm.history.where((e) => e["source"] == "orchestrator").length;

    String learningState;
    if (systemDecisions > aiDecisions) {
      learningState = "🧠 النظام أصبح ذكي ويعتمد على نفسه";
    } else {
      learningState = "🤖 النظام مازال في مرحلة التعلم";
    }

    // =========================
    // UI
    // =========================
    return Scaffold(
      appBar: AppBar(
        title: Text("🧠 Smart Dashboard"),
        centerTitle: true,
      ),
      drawer: MainDrawer(),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [

            // 🔥 KPIs
            Row(
              children: [
                expandedCard("💧 الماء", "${totalWater.toStringAsFixed(1)} L"),
                expandedCard("📊 الرطوبة", "${avgMoisture.toStringAsFixed(1)}%"),
              ],
            ),

            Row(
              children: [
                expandedCard("🤖 القرارات", "$decisions"),
                expandedCard("⚙️ الكفاءة", "$efficiency%"),
              ],
            ),

            SizedBox(height: 20),

            // 🔥 التعلم (جديد)
            title("🧠 حالة التعلم"),
            infoCard("📊 AI Decisions", "$aiDecisions"),
            infoCard("⚙️ System Decisions", "$systemDecisions"),
            infoCard("📈 حالة التعلم", learningState),

            SizedBox(height: 20),

            // 🔥 تحليل ذكي
            title("📊 التحليل الذكي"),
            infoCard("📈 الأداء", performance),
            infoCard("📉 الاتجاه", trend),
            infoCard("⚠️ الجفاف المتكرر", "$dryCount مرات"),

            SizedBox(height: 20),

            // 📊 رسم الرطوبة
            title("📊 تحليل الرطوبة"),

            Container(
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
                        farm.moistureHistory.length,
                        (i) => FlSpot(i.toDouble(), farm.moistureHistory[i]),
                      ),
                      isCurved: true,
                      barWidth: 3,
                    )
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // 🔮 توقع
            title("🔮 التوقع الأسبوعي"),

            Container(
              height: 200,
              child: LineChart(
                LineChartData(
                  lineBarsData: [
                    LineChartBarData(
                      spots: List.generate(
                        farm.weeklyForecast.length,
                        (i) => FlSpot(i.toDouble(), farm.weeklyForecast[i]),
                      ),
                      isCurved: true,
                    )
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // 📜 السجل (محسن)
            title("📜 سجل القرارات"),

            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: farm.history.length,
              itemBuilder: (context, index) {
                final item = farm.history.reversed.toList()[index];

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
            ),
          ],
        ),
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