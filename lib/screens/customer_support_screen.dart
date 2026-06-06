import 'package:flutter/material.dart';
import '../widgets/main_drawer.dart';

class CustomerSupportScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("خدمة العملاء"),
        centerTitle: true,
      ),
      drawer: MainDrawer(),

      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Hero(
              tag: 'support_icon',
              child: Icon(Icons.support_agent, size: 100, color: Colors.green),
            ),

            SizedBox(height: 24),

            Text(
              "هل تواجه مشكلة؟",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 12),

            Text(
              "فريق الدعم الفني متاح لمساعدتك فوراً في حل أي مشكلة تقنية أو استفسار حول نظام المزرعة الذكي.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 16),
            ),

            SizedBox(height: 40),

            _buildSupportCard(
              context,
              icon: Icons.phone,
              title: "اتصل بنا",
              subtitle: "772818919",
              tooltip: "الاتصال المباشر بالدعم الفني",
              onTapMessage: "جاري فتح لوحة الاتصال بالرقم 772818919...",
            ),

            SizedBox(height: 16),

            _buildSupportCard(
              context,
              icon: Icons.message,
              title: "واتساب",
              subtitle: "راسلنا مباشرة",
              tooltip: "المراسلة الفورية عبر واتساب",
              onTapMessage: "جاري الانتقال إلى محادثة واتساب...",
            ),

            SizedBox(height: 40),

            Text(
              "ساعات العمل: 8:00 ص - 10:00 م",
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String tooltip,
    required String onTapMessage,
  }) {
    return Semantics(
      label: "$title: $subtitle",
      hint: tooltip,
      button: true,
      child: Tooltip(
        message: tooltip,
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: ListTile(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(onTapMessage),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
            leading: CircleAvatar(
              backgroundColor: Colors.green.shade50,
              child: Icon(icon, color: Colors.green),
            ),
            title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(subtitle),
            trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ),
        ),
      ),
    );
  }
}
