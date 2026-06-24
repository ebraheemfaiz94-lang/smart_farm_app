import 'package:flutter/material.dart';
import '../widgets/main_drawer.dart';

class PestScreen extends StatefulWidget {
  @override
  _PestScreenState createState() => _PestScreenState();
}

class _PestScreenState extends State<PestScreen> {

  bool showResult = false;
  bool isAnalyzing = false;

  Future<void> analyze() async {
    if (isAnalyzing) return;

    setState(() {
      isAnalyzing = true;
      showResult = false;
    });

    // محاكاة وقت التحليل
    await Future.delayed(Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      isAnalyzing = false;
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
              label: "تحليل صور الآفات الزراعية",
              button: true,
              enabled: !isAnalyzing,
              child: Tooltip(
                message: "التقط صورة للمحصول المصاب لتحليلها ومعرفة العلاج المناسب",
                child: ElevatedButton.icon(
                  onPressed: isAnalyzing ? null : analyze,
                  icon: isAnalyzing
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.grey,
                          ),
                        )
                      : Icon(Icons.camera_alt),
                  label: Text(isAnalyzing ? "جاري التحليل..." : "التقاط صورة وتحليل"),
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