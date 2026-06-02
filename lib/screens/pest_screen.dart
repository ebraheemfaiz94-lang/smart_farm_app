import 'package:flutter/material.dart';
import '../widgets/main_drawer.dart';

class PestScreen extends StatefulWidget {
  @override
  _PestScreenState createState() => _PestScreenState();
}

class _PestScreenState extends State<PestScreen> {

  bool showResult = false;

  void analyze() {
    setState(() {
      showResult = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("العيادة الزراعية"),
        centerTitle: true,
      ),
      drawer: const MainDrawer(),

      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [

            // زر تصوير
            ElevatedButton.icon(
              onPressed: analyze,
              icon: Icon(Icons.camera_alt),
              label: Text("التقاط صورة وتحليل"),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
              ),
            ),

            SizedBox(height: 20),

            // النتائج
            if (showResult) ...[

              resultCard("🐛 اسم الآفة", "دودة ورق القطن"),
              resultCard("🧪 المبيد المقترح", "Lambda-cyhalothrin"),
              resultCard("⏳ مدة العلاج", "5 - 7 أيام"),

            ]
          ],
        ),
      ),
    );
  }

  Widget resultCard(String title, String value) {
    return Card(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15)),
      elevation: 4,
      margin: EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value),
      ),
    );
  }
}