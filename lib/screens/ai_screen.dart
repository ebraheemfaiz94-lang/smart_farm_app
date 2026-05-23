// 🔥 استيرادات + Hybrid AI
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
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
  bool _isProcessing = false;

  @override
  void dispose() {
    _scrollController.dispose();
    controller.dispose();
    super.dispose();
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

  // ==============================
  // 📍 GPS
  // ==============================
  Future<void> testLocation() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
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
      _scrollToBottom();
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  // ==============================
  // 🌦 الطقس
  // ==============================
  Future<void> getWeather() async {
    if (_isProcessing) return;
    try {

      if (currentLat == null) await testLocation();
      if (currentLat == null) return;

      setState(() => _isProcessing = true);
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
      _scrollToBottom();
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  // ==============================
  // 💬 إرسال رسالة
  // ==============================
  void sendMessage() async {
    if (_isProcessing) return;
    String text = controller.text.trim();
    if (text.isEmpty) return;

    setState(() => _isProcessing = true);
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
      _scrollToBottom();
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  // ==============================
  // 🌿 تحليل صورة
  // ==============================
  Future<void> pickAndAnalyzeImage() async {
    if (_isProcessing) return;
    try {
      final XFile? picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;

      setState(() => _isProcessing = true);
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
      _scrollToBottom();
    } finally {
      setState(() => _isProcessing = false);
    }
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
                    child: Text(msg["text"]!),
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
                  onPressed: _isProcessing ? null : pickAndAnalyzeImage,
                  icon: Icon(Icons.image),
                  label: Text("صورة"),
                ),
              ),
              Tooltip(
                message: "تحديد الموقع الجغرافي الحالي",
                child: ElevatedButton.icon(
                  onPressed: _isProcessing ? null : testLocation,
                  icon: Icon(Icons.location_on),
                  label: Text("موقعي"),
                ),
              ),
              Tooltip(
                message: "جلب بيانات الطقس الحالية للموقع",
                child: ElevatedButton.icon(
                  onPressed: _isProcessing ? null : getWeather,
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
                    enabled: !_isProcessing,
                    onSubmitted: (_) => sendMessage(),
                    decoration: InputDecoration(
                      hintText: "اسأل AI...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Semantics(
                  label: "إرسال السؤال",
                  button: true,
                  child: Tooltip(
                    message: "إرسال السؤال إلى المساعد الذكي",
                    child: ElevatedButton(
                      onPressed: _isProcessing ? null : sendMessage,
                      child: _isProcessing
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.grey,
                              ),
                            )
                          : Icon(Icons.send),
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