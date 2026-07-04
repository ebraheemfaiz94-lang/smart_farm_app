import 'package:flutter/material.dart';
import '../widgets/main_drawer.dart';

class SupportScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("خدمة العملاء")),
      drawer: const MainDrawer(),
      body: Center(
        child: Text("📞 772818919"),
      ),
    );
  }
}