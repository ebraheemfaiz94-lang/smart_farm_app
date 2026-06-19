import 'package:flutter/material.dart';
import '../widgets/main_drawer.dart';

class PestScreen extends StatefulWidget {
  @override
  _PestScreenState createState() => _PestScreenState();
}

class _PestScreenState extends State<PestScreen> {

  bool showResult = false;
  bool isLoading = false;

  void analyze() async {
    setState(() {
      isLoading = true;
      showResult = false;
    });

    await Future.delayed(Duration(seconds: 2));
    if (!mounted) return;

    setState(() {
      isLoading = false;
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
      drawer: MainDrawer(),

      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [

            // زر تصوير
            Semantics(
              label: "زر التقاط وتحليل الصورة",
              button: true,
              enabled: !isLoading,
              child: Tooltip(
                message: "التقاط صورة للمحصول وتحليلها للكشف عن الآفات",
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : analyze,
                  icon: isLoading
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(Icons.camera_alt),
                  label: Text(isLoading ? "جاري التحليل..." : "التقاط صورة وتحليل"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, 50),
                  ),
                ),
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