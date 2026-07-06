// 🔥 استيرادات + Hybrid AI
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../widgets/main_drawer.dart';
import '../services/plant_disease_service.dart';
import '../services/ai_engine.dart';
import '../services/hybrid_ai_service.dart';
import '../providers/farm_provider.dart';

class AIScreen extends StatefulWidget {
  @override
  _AIScreenState createState() => _AIScreenState();
}

class _AIScreenState extends State<AIScreen> {

  final TextEditingController controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Map<String, String>> messages = [];
  final ImagePicker picker = ImagePicker();

  double? currentLat;
  double? currentLon;

  // ==============================
  // 🧠 AI (استشارة فقط - بدون تحكم)
  // ==============================
  Future<String> askAI(String question) async {

    final farm = Provider.of<FarmProvider>(context, listen: false);

    // 🔥 Hybrid AI (تحليل فقط)
    final result = await HybridAIService.makeDecision(
      crop: farm.crop,
      stage: farm.stage,
      moisture: farm.moisture,
      temp: farm.temp,
      humidity: farm.humidity,
      wind: farm.wind,
      area: farm.area,
      irrigationType: farm.irrigationType,
      soilType: farm.soilType,
      history: farm.moistureHistory,
    );

    String decision = result["decision"];
    double water = result["water"];
    double predicted = result["predicted"];
    String aiDecision = result["aiDecision"];

    String prediction =
        predicted < 35 ? "⚠️ جفاف قادم" : "✅ مستقر";

    String next = AIEngine.predictNextIrrigation(
      moisture: farm.moisture,
      predicted: predicted,
    );

    // ❌❌❌ تم حذف updateDecision (مهم جداً)
    // AI ما يتحكم في النظام

    return
        "🤖 AI Analysis:\n\n"
        "🌱 ${farm.crop}\n"
        "📊 ${farm.stage}\n\n"
        "💧 الرطوبة: ${farm.moisture.toStringAsFixed(1)}\n"
        "🔮 المتوقع: ${predicted.toStringAsFixed(1)}\n\n"
        "🧠 القرار المقترح: $decision\n"
        "🤖 تحليل AI: $aiDecision\n"
        "⏱️ القادم: $next\n"
        "📊 الحالة: $prediction\n\n"
        "📌 سؤالك:\n$question";
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ==============================
  // 📍 GPS
  // ==============================
  Future<void> testLocation() async {
    try {
      if (kIsWeb) {
        currentLat = 15.3694;
        currentLon = 44.1910;
      } else {
        Position position = await Geolocator.getCurrentPosition();
        currentLat = position.latitude;
        currentLon = position.longitude;
      }

      messages.add({
        "sender": "bot",
        "text": "📍 موقعك:\n$currentLat , $currentLon"
      });

      setState(() {});
      _scrollToBottom();
    } catch (e) {
      messages.add({"sender": "bot","text": "❌ فشل تحديد الموقع"});
      setState(() {});
    }
  }

  // ==============================
  // 🌦 الطقس
  // ==============================
  Future<void> getWeather() async {
    try {

      if (currentLat == null) await testLocation();
      if (currentLat == null) return;

      messages.add({"sender": "bot", "text": "⏳ تحليل الطقس..."});
      setState(() {});
      _scrollToBottom();

      final url =
          "https://api.open-meteo.com/v1/forecast?latitude=$currentLat&longitude=$currentLon&current_weather=true";

      final response = await http.get(Uri.parse(url));
      final data = jsonDecode(response.body);
      final weather = data["current_weather"];

      messages.removeLast();
      messages.add({
        "sender": "bot",
        "text":
            "🌡 الحرارة: ${weather["temperature"]}\n"
            "🌬 الرياح: ${weather["windspeed"]}"
      });

      setState(() {});
      _scrollToBottom();
    } catch (e) {
      messages.add({"sender": "bot","text": "❌ فشل"});
      setState(() {});
    }
  }

  // ==============================
  // 💬 إرسال رسالة
  // ==============================
  void sendMessage() async {
    String text = controller.text.trim();
    if (text.isEmpty) return;

    messages.add({"sender": "user", "text": text});
    controller.clear();

    messages.add({"sender": "bot", "text": "⏳ AI يفكر..."});
    setState(() {});
    _scrollToBottom();

    try {
      String reply = await askAI(text);

      messages.removeLast();
      messages.add({"sender": "bot", "text": reply});
      setState(() {});
      _scrollToBottom();

    } catch (e) {
      messages.removeLast();
      messages.add({"sender": "bot", "text": "❌ خطأ"});
      setState(() {});
    }
  }

  // ==============================
  // 🌿 تحليل صورة
  // ==============================
  Future<void> pickAndAnalyzeImage() async {
    try {
      final XFile? picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;

      messages.add({"sender": "user", "text": "📸 تم رفع صورة"});
      messages.add({"sender": "bot", "text": "⏳ تحليل..."});
      setState(() {});
      _scrollToBottom();

      List<int> bytes = kIsWeb
          ? await picked.readAsBytes()
          : await File(picked.path).readAsBytes();

      String base64Image = base64Encode(bytes);

      final result =
          await PlantDiseaseService.detectDisease(base64Image);

      final farm = Provider.of<FarmProvider>(context, listen: false);

      farm.updateCrop(
        newCrop: result["plant"] ?? farm.crop,
        newStage: farm.stage,
        newArea: farm.area,
        newIrrigation: farm.irrigationType,
      );

      messages.removeLast();
      messages.add({
        "sender": "bot",
        "text":
            "🌱 ${result["plant"]}\n🦠 ${result["disease"]}\n💊 ${result["treatment"]}"
      });

      setState(() {});
      _scrollToBottom();
    } catch (e) {
      messages.add({"sender": "bot", "text": "❌ فشل"});
      setState(() {});
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final farm = Provider.of<FarmProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text("🤖 AI Assistant")),
      drawer: MainDrawer(),
      body: Column(
        children: [

          Container(
            width: double.infinity,
            padding: EdgeInsets.all(10),
            color: Colors.green.shade100,
            child: Text(
              "🌱 ${farm.crop} | 📊 ${farm.stage} | 📐 ${farm.area} م²",
              textAlign: TextAlign.center,
            ),
          ),

          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.all(10),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                bool isUser = msg["sender"] == "user";

                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: EdgeInsets.symmetric(vertical: 5),
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.green : Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Text(msg["text"]!),
                        if (!isUser) ...[
                          SizedBox(height: 5),
                          Semantics(
                            label: "نسخ النص",
                            button: true,
                            child: Tooltip(
                              message: "نسخ الرد إلى الحافظة",
                              child: InkWell(
                                onTap: () {
                                  Clipboard.setData(ClipboardData(text: msg["text"]!));
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text("تم نسخ النص إلى الحافظة"),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                },
                                child: Icon(Icons.copy, size: 16, color: Colors.blueGrey),
                              ),
                            ),
                          ),
                        ]
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Tooltip(
                message: "رفع صورة للمحصول لتشخيص الأمراض",
                child: ElevatedButton.icon(
                  onPressed: pickAndAnalyzeImage,
                  icon: Icon(Icons.image),
                  label: Text("صورة"),
                ),
              ),
              Tooltip(
                message: "تحديد الموقع الجغرافي الحالي",
                child: ElevatedButton.icon(
                  onPressed: testLocation,
                  icon: Icon(Icons.location_on),
                  label: Text("موقعي"),
                ),
              ),
              Tooltip(
                message: "جلب بيانات الطقس الحالية للموقع",
                child: ElevatedButton.icon(
                  onPressed: getWeather,
                  icon: Icon(Icons.cloud),
                  label: Text("طقس"),
                ),
              ),
            ],
          ),

          Padding(
            padding: EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: "اسأل AI...",
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => sendMessage(),
                  ),
                ),
                SizedBox(width: 8),
                Semantics(
                  label: "إرسال السؤال",
                  button: true,
                  child: Tooltip(
                    message: "إرسال السؤال إلى المساعد الذكي",
                    child: ElevatedButton(
                      onPressed: sendMessage,
                      child: Icon(Icons.send),
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}