import 'package:flutter/material.dart';

class SensorCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;

  const SensorCard({super.key, required this.title, required this.value, required this.unit}); // Bolt: Added const constructor

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 5),
      child: ListTile(
        title: Text(title),
        trailing: Text(
          "$value $unit",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}