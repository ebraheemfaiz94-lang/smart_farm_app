import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/main_drawer.dart';
import '../providers/farm_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  static Color _getColor(String status) {
    if (status == "خطر") return Colors.red;
    if (status == "تحذير") return Colors.orange;
    return Colors.green;
  }

  static String _getStatus(double moisture, double salinity) {
    if (moisture < 30 || salinity > 3) return "خطر";
    if (moisture < 40 || salinity > 2) return "تحذير";
    return "جيدة";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("📅 سجل البيانات"),
        centerTitle: true,
      ),
      drawer: MainDrawer(),
      body: Selector<FarmProvider, List<Map<String, dynamic>>>(
        selector: (_, farm) => farm.history,
        builder: (context, history, _) {
          return history.isEmpty
              ? const Center(child: Text("لا توجد بيانات بعد"))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    // Bolt: Reverse chronological order with O(1) indexing
                    final item = history[history.length - 1 - index];

                    double moisture = item["moisture"];
                    double salinity = item["salinity"];
                    double temp = item["temp"];
                    double water = item["water"];

                    String decision = item["decision"];
                    String time = item["time"];

                    String status = _getStatus(moisture, salinity);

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
                            Text(
                                "💦 الماء المستخدم: ${water.toStringAsFixed(2)} لتر"),
                          ],
                        ),
                        trailing: Text(
                          status,
                          style: TextStyle(
                            color: _getColor(status),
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