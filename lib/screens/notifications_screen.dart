import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';

import '../widgets/main_drawer.dart';
import '../providers/farm_provider.dart';

class NotificationsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Bolt: Optimized with Selector and semantic equality checks to prevent unnecessary rebuilds
    return Scaffold(
      appBar: AppBar(
        title: Text("🔔 الإشعارات الذكية"),
        centerTitle: true,
      ),
      drawer: MainDrawer(),
      body: Selector<FarmProvider, _AlertsData>(
        selector: (_, farm) => _AlertsData.fromFarm(farm),
        builder: (context, data, _) {
          final alerts = data.alerts;

          if (alerts.isEmpty) {
            return Center(child: Text("لا توجد إشعارات"));
          }

          return ListView.builder(
            itemCount: alerts.length,
            padding: EdgeInsets.symmetric(vertical: 6),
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

// Bolt: Data containers for Selector to keep build method clean and optimized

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
  int get hashCode => title.hashCode ^ desc.hashCode ^ color.hashCode ^ priority.hashCode;
}

class _AlertsData {
  final List<_Alert> alerts;

  _AlertsData({required this.alerts});

  factory _AlertsData.fromFarm(FarmProvider farm) {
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

    double moisture = farm.moisture;
    double temp = farm.temp;
    double salinity = farm.salinity;

    // =========================
    // 🔴 خطر عالي
    // =========================
    if (moisture < 25) {
      addAlert("🚨 جفاف خطير", "التربة جافة جداً - تدخل فوري", Colors.red, 3);
    }

    if (salinity > 3) {
      addAlert("🚨 ملوحة خطيرة", "خطر على النبات", Colors.red, 3);
    }

    if (farm.irrigationDecision.contains("🚨")) {
      addAlert("🚿 قرار طارئ", farm.irrigationDecision, Colors.redAccent, 3);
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

    if (farm.prediction.contains("جفاف")) {
      addAlert("🔮 جفاف قادم", "يفضل ري استباقي", Colors.deepOrange, 2);
    }

    // =========================
    // 🧠 التعلم الحقيقي (Pattern)
    // =========================
    if (farm.history.length >= 5) {
      int dryCount = farm.history.where((e) => (e["moisture"] ?? 0) < 30).length;

      if (dryCount >= 3) {
        addAlert("📉 مشكلة متكررة", "النظام لاحظ جفاف متكرر", Colors.redAccent, 3);
      }
    }

    // =========================
    // ⚡️ تغير سريع
    // =========================
    if (farm.moistureHistory.length >= 2) {
      double last = farm.moistureHistory.last;
      double prev = farm.moistureHistory[farm.moistureHistory.length - 2];

      if ((prev - last) > 10) {
        addAlert("⚡️ انخفاض سريع", "الرطوبة تنخفض بسرعة", Colors.orangeAccent, 2);
      }
    }

    // =========================
    // ℹ️ معلومات
    // =========================
    if (farm.nextIrrigation.isNotEmpty) {
      addAlert("⏱️ الري القادم", farm.nextIrrigation, Colors.green, 1);
    }

    if (farm.prediction.isNotEmpty) {
      addAlert("🔮 التوقع", farm.prediction, Colors.teal, 1);
    }

    // =========================
    // ✅ طبيعي
    // =========================
    if (alerts.isEmpty) {
      addAlert("✅ الوضع مستقر", "كل القيم طبيعية", Colors.green, 1);
    }

    // 🔥 ترتيب حسب الأهمية
    alerts.sort((a, b) => b.priority.compareTo(a.priority));

    return _AlertsData(alerts: alerts);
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