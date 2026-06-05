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

            Semantics(
              label: "اتصال بالدعم الفني",
              button: true,
              child: Tooltip(
                message: "اتصال هاتفي بمركز الدعم",
                child: Card(
                  child: ListTile(
                    leading: Icon(Icons.phone, color: Colors.green),
                    title: Text("اتصل بنا"),
                    subtitle: Text("772818919"),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("جاري الاتصال بالدعم الفني..."),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            SizedBox(height: 20),

            Semantics(
              label: "مراسلة الدعم عبر واتساب",
              button: true,
              child: Tooltip(
                message: "فتح محادثة واتساب مع الدعم الفني",
                child: Card(
                  child: ListTile(
                    leading: Icon(Icons.message, color: Colors.green),
                    title: Text("واتساب"),
                    subtitle: Text("راسلنا مباشرة"),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("جاري فتح واتساب للتواصل مع الدعم..."),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}