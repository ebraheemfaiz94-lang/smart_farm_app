import 'package:flutter/material.dart';
import '../widgets/main_drawer.dart';

class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("الإعدادات")),
      drawer: MainDrawer(),
      body: Center(
        child: Text("⚙️ إعدادات التطبيق"),
      ),
    );
  }
}