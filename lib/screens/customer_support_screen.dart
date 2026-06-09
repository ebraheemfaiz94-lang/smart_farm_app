import 'package:flutter/material.dart';
import '../widgets/main_drawer.dart';

class CustomerSupportScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("خدمة العملاء"),
        centerTitle: true,
      ),
      drawer: MainDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Hero(
              tag: 'support_icon',
              child: Icon(Icons.support_agent, size: 80, color: Colors.green),
            ),
            const SizedBox(height: 20),
            const Text(
              "هل تواجه مشكلة؟",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "تواصل معنا وسنساعدك فوراً عبر القنوات المتاحة",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 30),
            _buildSupportCard(
              context,
              icon: Icons.phone,
              title: "اتصل بنا",
              subtitle: "772818919",
              tooltip: "الاتصال المباشر بالدعم الفني",
              semanticsLabel: "زر الاتصال الهاتفي بالدعم الفني",
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("جاري تحويلك لطلب الاتصال..."),
                    backgroundColor: Colors.green,
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildSupportCard(
              context,
              icon: Icons.message,
              title: "واتساب",
              subtitle: "راسلنا مباشرة عبر واتساب",
              tooltip: "فتح محادثة واتساب مع الدعم الفني",
              semanticsLabel: "زر المراسلة عبر واتساب",
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("جاري فتح تطبيق واتساب..."),
                    backgroundColor: Colors.green,
                  ),
                );
              },
            ),
            const SizedBox(height: 40),
            const Text(
              "ساعات العمل: 8:00 ص - 10:00 م",
              style: TextStyle(color: Colors.grey, fontSize: 14),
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
    required String semanticsLabel,
    required VoidCallback onTap,
  }) {
    return Semantics(
      label: semanticsLabel,
      button: true,
      child: Tooltip(
        message: tooltip,
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.withAlpha(25),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.green),
              ),
              title: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(subtitle),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ),
          ),
        ),
      ),
    );
  }
}
