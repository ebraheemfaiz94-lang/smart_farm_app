import 'package:flutter/material.dart';
import "package:flutter/foundation.dart";
import 'package:provider/provider.dart';

import '../widgets/main_drawer.dart';
import '../providers/farm_provider.dart';

class NotificationsScreen extends StatelessWidget {


  @override
  Widget build(BuildContext context) {
    // Bolt: Optimized with Selector to minimize rebuilds
    return Scaffold(
      appBar: AppBar(
        title: Text("🔔 الإشعارات الذكية"),
        centerTitle: true,
      ),
      drawer: MainDrawer(),
      body: Selector<FarmProvider, _AlertsData>(
        selector: (_, farm) => _AlertsData(
          moisture: farm.moisture,
          temp: farm.temp,
          salinity: farm.salinity,
          irrigationDecision: farm.irrigationDecision,
          prediction: farm.prediction,
          nextIrrigation: farm.nextIrrigation,
          history: farm.history,
          moistureHistory: farm.moistureHistory,
        ),
        builder: (context, data, _) {
          final alerts = data.alerts;
          return ListView.builder(
            itemCount: alerts.length,
            itemBuilder: (context, index) {
              final alert = alerts[index];

              return Card(
                margin: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                elevation: 4,
                child: ListTile(
                  leading: Icon(Icons.warning, color: alert.color),
                  title: Text(
                    alert.title,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(alert.desc),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
// Bolt: Data classes for Selector optimization

class _Alert {
  final String title;
  final String desc;
  final Color color;
  final int priority;

  _Alert({
    required this.title,
    required this.desc,
    required this.color,
    required this.priority,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _Alert &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          desc == other.desc &&
          color == other.color &&
          priority == other.priority;

  @override
  int get hashCode => Object.hash(title, desc, color, priority);
}

class _AlertsData {
  final List<_Alert> alerts;

  _AlertsData({
    required double moisture,
    required double temp,
    required double salinity,
    required String irrigationDecision,
    required String prediction,
    required String nextIrrigation,
    required List<Map<String, dynamic>> history,
    required List<double> moistureHistory,
  }) : alerts = _generate(
          moisture,
          temp,
          salinity,
          irrigationDecision,
          prediction,
          nextIrrigation,
          history,
          moistureHistory,
        );

  static List<_Alert> _generate(
    double moisture,
    double temp,
    double salinity,
    String irrigationDecision,
    String prediction,
    String nextIrrigation,
    List<Map<String, dynamic>> history,
    List<double> moistureHistory,
  ) {
    List<_Alert> alerts = [];
    Set<String> added = {};

    void addAlert(String title, String desc, Color color, int priority) {
      if (!added.contains(title)) {
        alerts.add(_Alert(
          title: title,
          desc: desc,
          color: color,
          priority: priority,
        ));
        added.add(title);
      }
    }

    // =========================
    // 🔴 خطر عالي
    // =========================
    if (moisture < 25) {
      addAlert("🚨 جفاف خطير", "التربة جافة جداً - تدخل فوري", Colors.red, 3);
    }

    if (salinity > 3) {
      addAlert("🚨 ملوحة خطيرة", "خطر على النبات", Colors.red, 3);
    }

    if (irrigationDecision.contains("🚨")) {
      addAlert("🚿 قرار طارئ", irrigationDecision, Colors.redAccent, 3);
    }

    // =========================
    // 🟠 متوسط
    // =========================
    if (moisture >= 25 && moisture < 40) {
      addAlert("⚠️ تحتاج ري", "الرطوبة منخفضة", Colors.orange, 2);
    }

    if (salinity > 2.5 && salinity <= 3) {
      addAlert("⚗️ ملوحة مرتفعة", "راقب التربة", Colors.purple, 2);
    }

    if (temp > 35) {
      addAlert("🌡 حرارة مرتفعة", "يزيد استهلاك الماء", Colors.deepOrange, 2);
    }

    if (prediction.contains("جفاف")) {
      addAlert("🔮 جفاف قادم", "يفضل ري استباقي", Colors.deepOrange, 2);
    }

    // =========================
    // 🧠 التعلم الحقيقي (Pattern)
    // =========================
    if (history.length >= 5) {
      int dryCount = history.where((e) => (e["moisture"] ?? 0) < 30).length;

      if (dryCount >= 3) {
        addAlert("📉 مشكلة متكررة", "النظام لاحظ جفاف متكرر", Colors.redAccent, 3);
      }
    }

    // =========================
    // ⚡️ تغير سريع
    // =========================
    if (moistureHistory.length >= 2) {
      double last = moistureHistory.last;
      double prev = moistureHistory[moistureHistory.length - 2];

      if ((prev - last) > 10) {
        addAlert("⚡️ انخفاض سريع", "الرطوبة تنخفض بسرعة", Colors.orangeAccent, 2);
      }
    }

    // =========================
    // ℹ️ معلومات
    // =========================
    if (nextIrrigation.isNotEmpty) {
      addAlert("⏱️ الري القادم", nextIrrigation, Colors.green, 1);
    }

    if (prediction.isNotEmpty) {
      addAlert("🔮 التوقع", prediction, Colors.teal, 1);
    }

    // =========================
    // ✅ طبيعي
    // =========================
    if (alerts.isEmpty) {
      addAlert("✅ الوضع مستقر", "كل القيم طبيعية", Colors.green, 1);
    }

    // 🔥 ترتيب حسب الأهمية
    alerts.sort((a, b) => b.priority.compareTo(a.priority));

    return alerts;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _AlertsData &&
          runtimeType == other.runtimeType &&
          listEquals(alerts, other.alerts);

  @override
  int get hashCode => Object.hashAll(alerts);
}
