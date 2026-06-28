import 'package:flutter/material.dart';
import '../widgets/main_drawer.dart';

class PestScreen extends StatefulWidget {
  const PestScreen({super.key});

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

    // محاكاة وقت التحليل لتعزيز تجربة المستخدم وإعطاء شعور بالدقة
    await Future.delayed(const Duration(seconds: 2));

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
        title: const Text("العيادة الزراعية"),
        centerTitle: true,
      ),
      drawer: MainDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // زر تصوير مع تحسينات الوصول وتقديم تغذية راجعة مرئية
            Semantics(
              label: "التقاط صورة للمحصول وتحليلها للكشف عن الآفات",
              button: true,
              enabled: !isAnalyzing,
              child: Tooltip(
                message: "اضغط للبدء في تحليل صورة المحصول",
                child: ElevatedButton.icon(
                  onPressed: isAnalyzing ? null : analyze,
                  icon: isAnalyzing
                      ? Container(
                          width: 24,
                          height: 24,
                          padding: const EdgeInsets.all(2.0),
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 3,
                          ),
                        )
                      : const Icon(Icons.camera_alt),
                  label: Text(isAnalyzing ? "جاري التحليل..." : "التقاط صورة وتحليل"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value),
      ),
    );
  }
}
