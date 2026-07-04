import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/main_drawer.dart';
import '../providers/farm_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Color getColor(String status) {
    if (status == "خطر") return Colors.red;
    if (status == "تحذير") return Colors.orange;
    return Colors.green;
  }

  String getStatus(double moisture, double salinity) {
    if (moisture < 30 || salinity > 3) return "خطر";
    if (moisture < 40 || salinity > 2) return "تحذير";
    return "جيدة";
  }

  @override
  Widget build(BuildContext context) {
    // Bolt: Optimized with Selector to prevent redundant full-screen rebuilds
    // Screen will only rebuild when the history list reference changes
    return Scaffold(
      appBar: AppBar(
        title: Text("📅 سجل البيانات"),
        centerTitle: true,
      ),
      drawer: const MainDrawer(),
      body: Selector<FarmProvider, List<Map<String, dynamic>>>(
        selector: (_, farm) => farm.history,
        builder: (context, history, _) {
          if (history.isEmpty) {
            return Center(child: Text("لا توجد بيانات بعد"));
          }

          // Bolt: Reverse history once to show newest first and avoid O(N^2) complexity in itemBuilder
          final reversedHistory = history.reversed.toList();

          return ListView.builder(
            padding: EdgeInsets.all(12),
            itemCount: reversedHistory.length,
            itemBuilder: (context, index) {
              final item = reversedHistory[index];

              double moisture = item["moisture"];
              double salinity = item["salinity"];
              double temp = item["temp"];
              double water = item["water"];

              String decision = item["decision"];
              String time = item["time"];

                String status = getStatus(moisture, salinity);

                return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  elevation: 4,
                  margin: EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: Icon(Icons.history, color: Colors.green),

                    title: Text(
                      "📍 $time",
                      style: TextStyle(fontWeight: FontWeight.bold),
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