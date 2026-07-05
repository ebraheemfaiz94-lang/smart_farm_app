import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../widgets/main_drawer.dart';
import '../providers/farm_provider.dart';

class AnalyticsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {

    final farm = Provider.of<FarmProvider>(context);

    // =========================
    // 💧 إجمالي الماء
    // =========================
    double totalWater = farm.history.fold(
      0,
      (sum, item) => sum + (item["water"] ?? 0),
    );

    // =========================
    // 📊 متوسط الرطوبة
    // =========================
    double avgMoisture = farm.moistureHistory.isNotEmpty
        ? farm.moistureHistory.reduce((a, b) => a + b) /
            farm.moistureHistory.length
        : 0;

    // =========================
    // ⚙️ كفاءة الري (ذكية)
    // =========================
    double efficiency;

    if (avgMoisture >= 50 && avgMoisture <= 70) {
      efficiency = 90;
    } else if (avgMoisture >= 40 && avgMoisture < 50) {
      efficiency = 75;
    } else {
      efficiency = 60;
    }

    // =========================
    // 🌱 الأداء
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
    // 🤖 Insight (🔥 أهم شيء)
    // =========================
    String insight;

    if (avgMoisture < 40) {
      insight = "🚨 التربة جافة باستمرار، راجع نظام الري";
    } else if (avgMoisture > 75) {
      insight = "⚠️ الري زائد، قد يسبب مشاكل جذور";
    } else if (trend.contains("📉")) {
      insight = "📉 الرطوبة تنخفض، قد تحتاج تعديل الري";
    } else {
      insight = "✅ النظام يعمل بكفاءة ممتازة";
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("📊 التحليلات الذكية"),
        centerTitle: true,
      ),
      drawer: const MainDrawer(),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [

            // =========================
            // 🔥 KPIs
            // =========================
            Row(
              children: [
                expandedCard("💧 الماء", "${totalWater.toStringAsFixed(1)} L"),
                expandedCard("📊 الرطوبة", "${avgMoisture.toStringAsFixed(1)}%"),
              ],
            ),

            Row(
              children: [
                expandedCard("⚙️ الكفاءة", "$efficiency%"),
                expandedCard("📈 الاتجاه", trend),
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
                subtitle: Text(insight),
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
                      spots: List.generate(
                        farm.moistureHistory.length,
                        (i) => FlSpot(i.toDouble(), farm.moistureHistory[i]),
                      ),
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

            // =========================
            // 📋 معلومات
            // =========================
            title("📋 معلومات عامة"),

            infoCard("🌱 المحصول", farm.crop),
            infoCard("📊 المرحلة", farm.stage),
            infoCard("📐 المساحة", "${farm.area} م²"),
            infoCard("🌱 حالة التربة", performance),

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