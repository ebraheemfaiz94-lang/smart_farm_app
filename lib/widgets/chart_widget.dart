import 'package:flutter/material.dart';

class ChartWidget extends StatelessWidget {
  final String title;

  ChartWidget({required this.title});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8),
      child: Container(
        height: 150,
        padding: EdgeInsets.all(8),
        child: Center(
          child: Text("رسم بياني: $title"),
        ),
      ),
    );
  }
}