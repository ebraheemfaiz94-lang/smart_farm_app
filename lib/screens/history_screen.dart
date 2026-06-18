import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/main_drawer.dart';
import '../providers/farm_provider.dart';

class HistoryScreen extends StatelessWidget {

  static Color getColor(String status) {
    if (status == "خطر") return Colors.red;
    if (status == "تحذير") return Colors.orange;
    return Colors.green;
  }

  static String getStatus(double moisture, double salinity) {
    if (moisture < 30 || salinity > 3) return "خطر";
    if (moisture < 40 || salinity > 2) return "تحذير";
    return "جيدة";
  }

  @override
  Widget build(BuildContext context) {
    // Bolt: Optimized with Selector to scope rebuilds to the history list only
    return Scaffold(
      appBar: AppBar(
        title: const Text("📅 سجل البيانات"),
        centerTitle: true,
      ),
      drawer: MainDrawer(),
      body: Selector<FarmProvider, List<Map<String, dynamic>>>(
        selector: (_, farm) => farm.history,
        builder: (context, history, _) {
          if (history.isEmpty) {
            return const Center(child: Text("لا توجد بيانات بعد"));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: history.length,
            itemBuilder: (context, index) {
              // Bolt: O(1) reverse indexing to show latest items first
              final item = history[history.length - 1 - index];

              final double moisture = item["moisture"];
              final double salinity = item["salinity"];
              final double temp = item["temp"];
              final double water = item["water"];

              final String decision = item["decision"];
              final String time = item["time"];

              final String status = getStatus(moisture, salinity);

              return Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.history, color: Colors.green),
                  title: Text(
                    "📍 $time",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("💧 الرطوبة: ${moisture.toStringAsFixed(1)}%"),
                      Text("⚗️ الملوحة: ${salinity.toStringAsFixed(2)}"),
                      Text("🌡 الحرارة: ${temp.toStringAsFixed(1)}°C"),
                      Text("🚿 القرار: $decision"),
                      Text("💦 الماء المستخدم: ${water.toStringAsFixed(2)} لتر"),
                    ],
                  ),
                  trailing: Text(
                    status,
                    style: TextStyle(
                      color: getColor(status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}