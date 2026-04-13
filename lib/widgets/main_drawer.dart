import 'package:flutter/material.dart';

// 🔥 استيراد كل الشاشات
import '../screens/home_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/crop_screen.dart';
import '../screens/store_screen.dart';
import '../screens/ai_screen.dart';
import '../screens/smart_dashboard_screen.dart'; // 🔥 الجديد
import '../screens/history_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/support_screen.dart';

class MainDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [

          // 🔰 الهيدر
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green, Colors.green.shade700],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.agriculture, color: Colors.white, size: 40),
                SizedBox(height: 10),
                Text(
                  "Farm Smart",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  "نظام إدارة المزرعة الذكي",
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          // 📱 الأساسية
          item(context, "🏠 الرئيسية", HomeScreen()),
          item(context, "🔔 الإشعارات", NotificationsScreen()),
          item(context, "🌿 إدارة المحصول", CropScreen()),
          item(context, "🏪 متجر القطع", StoreScreen()),

          Divider(),

          // 🤖 الذكاء
          item(context, "🤖 العيادة الذكية", AIScreen()),
          item(context, "🧠 التحليلات الذكية", SmartDashboardScreen()), // 🔥 هنا الدمج
          item(context, "📅 سجل البيانات", HistoryScreen()),

          Divider(),

          // ⚙️ المستخدم
          item(context, "👤 الحساب", ProfileScreen()),
          item(context, "⚙️ الإعدادات", SettingsScreen()),
          item(context, "🛠 خدمة العملاء", SupportScreen()),
        ],
      ),
    );
  }

  // 🔁 عنصر تنقل
  Widget item(BuildContext context, String title, Widget page) {
    return ListTile(
      title: Text(title),
      leading: Icon(Icons.circle, size: 10, color: Colors.green),
      onTap: () {
        Navigator.pop(context);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
    );
  }
}