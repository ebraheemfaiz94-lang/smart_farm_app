import 'package:flutter/material.dart';
import '../widgets/main_drawer.dart';

class StoreScreen extends StatelessWidget {

  final List<Map<String, String>> parts = [

    {"name": "ESP32", "desc": "وحدة التحكم الرئيسية"},
    {"name": "ESP32 إضافي", "desc": "للوحدات الفرعية"},
    {"name": "LoRa SX1278", "desc": "نقل البيانات لمسافات بعيدة"},
    {"name": "هوائي LoRa", "desc": "تحسين الإشارة"},

    {"name": "حساس رطوبة التربة", "desc": "قياس رطوبة التربة"},
    {"name": "حساس الملوحة EC", "desc": "قياس ملوحة التربة"},
    {"name": "حساس تدفق الماء", "desc": "قياس استهلاك الماء"},
    {"name": "حساس مستوى الماء", "desc": "مراقبة الخزان"},
    {"name": "حساس حرارة DS18B20", "desc": "قياس الحرارة"},

    {"name": "حساس التيار ACS712", "desc": "قياس استهلاك الكهرباء"},
    {"name": "حساس الجهد", "desc": "مراقبة الجهد الكهربائي"},

    {"name": "Relay", "desc": "تشغيل الأجهزة"},
    {"name": "Contactor صناعي", "desc": "تحكم قوي للأحمال"},
    {"name": "صمام ماء 12V", "desc": "فتح وإغلاق الماء"},

    {"name": "شاشة LCD 20x4", "desc": "عرض البيانات"},
    {"name": "أزرار", "desc": "تحكم يدوي"},
    {"name": "Rotary Encoder", "desc": "تحكم دقيق"},

    {"name": "Micro SD Module", "desc": "تخزين البيانات"},
    {"name": "Micro SD 16GB", "desc": "ذاكرة"},

    {"name": "RTC DS3231", "desc": "ساعة دقيقة"},

    {"name": "Power Supply 12V", "desc": "مزود طاقة"},
    {"name": "Power Supply 5V", "desc": "مزود طاقة"},

    {"name": "بطارية احتياطية", "desc": "تشغيل عند انقطاع الكهرباء"},
    {"name": "منظم شحن شمسي", "desc": "نظام الطاقة الشمسية"},

    {"name": "قاطع كهربائي + Fuse", "desc": "حماية النظام"},

    {"name": "علبة IP65", "desc": "حماية ضد الماء"},
    {"name": "Cable Glands", "desc": "تنظيم الأسلاك"},
    {"name": "DIN Rail", "desc": "تركيب احترافي"},
    {"name": "Terminal Blocks", "desc": "توصيل الأسلاك"},
    {"name": "أسلاك وكابلات", "desc": "توصيل النظام"},

  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("🏪 متجر القطع"),
        centerTitle: true,
      ),
      drawer: MainDrawer(),

      body: ListView.builder(
        itemCount: parts.length,
        itemBuilder: (context, index) {
          final item = parts[index];
          final String name = item["name"]!;

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            elevation: 3,
            child: ListTile(
              leading: const Icon(Icons.memory, color: Colors.green),
              title: Text(name),
              subtitle: Text(item["desc"]!),
              trailing: Semantics(
                label: "طلب $name",
                button: true,
                child: Tooltip(
                  message: "إرسال طلب شراء لـ $name",
                  child: TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("تم إضافة $name إلى قائمة الطلبات"),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    child: const Text(
                      "طلب",
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}