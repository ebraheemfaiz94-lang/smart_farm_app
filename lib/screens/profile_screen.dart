import 'package:flutter/material.dart';
import '../widgets/main_drawer.dart';

class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("الحساب")),
      drawer: const MainDrawer(),
      body: Column(
        children: [
          Text("اسم المزارع: إبراهيم"),
          Text("المزرعة: مزرعتي"),
        ],
      ),
    );
  }
}