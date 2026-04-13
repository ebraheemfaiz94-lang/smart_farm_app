import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'firebase_options.dart';
import 'services/crop_service.dart';

// 🔥 Provider
import 'providers/farm_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // 🔥 تشغيل Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // 🔥 تحميل Dataset (FAO)
    await CropService.loadCrops();

  } catch (e) {
    print("Startup Error: $e");
  }

  runApp(const FarmApp());
}

class FarmApp extends StatelessWidget {
  const FarmApp({super.key}); // 🔥 تحسين احترافي

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // 🔥 النظام الرئيسي للمزرعة
        ChangeNotifierProvider<FarmProvider>(
          create: (_) => FarmProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Farm Smart',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.green,
        ),
        home: HomeScreen(),
      ),
    );
  }
}