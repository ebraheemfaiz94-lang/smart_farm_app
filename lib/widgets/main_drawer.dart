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
  const MainDrawer({super.key}); // Bolt: Added const constructor for better performance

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
          // Bolt: Used lazy instantiation with builders to avoid creating all screens on every drawer build
          item(context, "الرئيسية", () => HomeScreen(), Icons.home, "الانتقال إلى الصفحة الرئيسية"),
          item(context, "الإشعارات", () => NotificationsScreen(), Icons.notifications, "عرض الإشعارات"),
          item(context, "إدارة المحصول", () => CropScreen(), Icons.grass, "إدارة المحاصيل والري"),
          item(context, "متجر القطع", () => StoreScreen(), Icons.shopping_cart, "تسوق قطع المزرعة الذكية"),

          Divider(),

          // 🤖 الذكاء
          item(context, "العيادة الذكية", () => AIScreen(), Icons.psychology, "استشارة الذكاء الاصطناعي للمحاصيل"),
          item(context, "التحليلات الذكية", () => SmartDashboardScreen(), Icons.analytics, "عرض تحليلات البيانات المتقدمة"),
          item(context, "سجل البيانات", () => HistoryScreen(), Icons.history, "عرض سجل بيانات الحساسات"),

          Divider(),

          // ⚙️ المستخدم
          item(context, "الحساب", () => ProfileScreen(), Icons.person, "إدارة الملف الشخصي"),
          item(context, "الإعدادات", () => SettingsScreen(), Icons.settings, "ضبط إعدادات التطبيق"),
          item(context, "خدمة العملاء", () => SupportScreen(), Icons.support_agent, "التواصل مع الدعم الفني"),
        ],
      ),
    );
  }

  // 🔁 عنصر تنقل (Bolt: Optimized to accept a builder instead of an instance)
  Widget item(BuildContext context, String title, Widget Function() builder, IconData icon, String tooltip) {
    return Semantics(
      label: title,
      hint: tooltip,
      child: Tooltip(
        message: tooltip,
        child: ListTile(
          title: Text(title),
          leading: Icon(icon, color: Colors.green),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => builder()),
            );
          },
        ),
      ),
    );
  }
}
