import 'package:flutter/material.dart';
import '../widgets/main_drawer.dart';

class CustomerSupportScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("خدمة العملاء"),
      ),
      drawer: MainDrawer(),

      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [

            Icon(Icons.support_agent, size: 80, color: Colors.green),

            SizedBox(height: 20),

            Text(
              "هل تواجه مشكلة؟",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 10),

            Text(
              "تواصل معنا وسنساعدك فوراً",
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 30),

            _supportCard(
              context,
              icon: Icons.phone,
              title: "اتصل بنا",
              subtitle: "772818919",
              tooltip: "الاتصال بالدعم الفني",
              semanticLabel: "اتصل بنا على الرقم 772818919",
            ),

            SizedBox(height: 20),

            _supportCard(
              context,
              icon: Icons.message,
              title: "واتساب",
              subtitle: "راسلنا مباشرة",
              tooltip: "المراسلة عبر واتساب",
              semanticLabel: "فتح محادثة واتساب مع الدعم الفني",
            ),
          ],
        ),
      ),
    );
  }

  Widget _supportCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String tooltip,
    required String semanticLabel,
  }) {
    return Semantics(
      label: semanticLabel,
      button: true,
      child: Tooltip(
        message: tooltip,
        child: Card(
          elevation: 2,
          child: ListTile(
            leading: Icon(icon, color: Colors.green),
            title: Text(title),
            subtitle: Text(subtitle),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("جاري تحويلك لـ $title..."),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}