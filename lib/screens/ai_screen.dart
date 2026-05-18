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

  bool isThinking = false;

  double? currentLat;
  double? currentLon;

  @override
  void initState() {
    super.initState();
    // Palette: Initial welcome message to avoid empty state
    messages.add({
      "sender": "bot",
      "text": "مرحباً بك في المساعد الذكي! 🌿 كيف يمكنني مساعدتك في مزرعتك اليوم؟"
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    controller.dispose();
    super.dispose();
  }

  // Palette: Auto-scroll to the bottom of the list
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
        "🤖 تحليل الذكاء الاصطناعي:\n\n"
        "🌱 المحصول: ${farm.crop}\n"
        "📊 المرحلة: ${farm.stage}\n\n"
        "💧 الرطوبة الحالية: ${farm.moisture.toStringAsFixed(1)}%\n"
        "🔮 الرطوبة المتوقعة: ${predicted.toStringAsFixed(1)}%\n\n"
        "🧠 القرار المقترح: $decision\n"
        "🤖 تحليل النظام: $aiDecision\n"
        "⏱️ موعد الري القادم: $next\n"
        "📊 حالة التوقع: $prediction\n\n"
        "📌 سؤالك:\n$question";
  }

  // ==============================
  // 📍 GPS
  // ==============================
  Future<void> testLocation({bool manageLoading = true}) async {
    if (manageLoading) setState(() => isThinking = true);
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
        "text": "📍 تم تحديد موقعك:\n$currentLat , $currentLon"
      });

      setState(() {});
      _scrollToBottom();
    } catch (e) {
      messages.add({"sender": "bot","text": "❌ فشل تحديد الموقع"});
      setState(() {});
      _scrollToBottom();
    } finally {
      if (manageLoading) setState(() => isThinking = false);
    }
  }

  // ==============================
  // 🌦 الطقس
  // ==============================
  Future<void> getWeather() async {
    setState(() => isThinking = true);
    try {

      if (currentLat == null) await testLocation(manageLoading: false);
      if (currentLat == null) return;

      messages.add({"sender": "bot", "text": "⏳ جاري جلب بيانات الطقس..."});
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
            "🌦 بيانات الطقس الحالية:\n"
            "🌡 درجة الحرارة: ${weather["temperature"]}°C\n"
            "🌬 سرعة الرياح: ${weather["windspeed"]} كم/س"
      });

      setState(() {});
      _scrollToBottom();
    } catch (e) {
      messages.add({"sender": "bot","text": "❌ فشل في جلب بيانات الطقس"});
      setState(() {});
      _scrollToBottom();
    } finally {
      setState(() => isThinking = false);
    }
  }

  // ==============================
  // 💬 إرسال رسالة
  // ==============================
  void sendMessage() async {
    String text = controller.text.trim();
    if (text.isEmpty || isThinking) return;

    setState(() {
      isThinking = true;
      messages.add({"sender": "user", "text": text});
    });
    controller.clear();
    _scrollToBottom();

    messages.add({"sender": "bot", "text": "⏳ المساعد يفكر..."});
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
      messages.add({"sender": "bot", "text": "❌ حدث خطأ في التواصل مع المساعد"});
      setState(() {});
      _scrollToBottom();
    } finally {
      setState(() => isThinking = false);
    }
  }

  // ==============================
  // 🌿 تحليل صورة
  // ==============================
  Future<void> pickAndAnalyzeImage() async {
    setState(() => isThinking = true);
    try {
      final XFile? picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;

      messages.add({"sender": "user", "text": "📸 تم رفع صورة للمحصول"});
      messages.add({"sender": "bot", "text": "⏳ جاري تحليل الصورة وتشخيص الحالة..."});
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
            "✅ نتائج التحليل:\n🌱 المحصول: ${result["plant"]}\n🦠 المرض: ${result["disease"]}\n💊 العلاج المقترح: ${result["treatment"]}"
      });

      setState(() {});
      _scrollToBottom();
    } catch (e) {
      messages.add({"sender": "bot", "text": "❌ فشل تحليل الصورة"});
      setState(() {});
      _scrollToBottom();
    } finally {
      setState(() => isThinking = false);
    }
  }

  @override
  Widget build(BuildContext context) {

    final farm = Provider.of<FarmProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text("🤖 المساعد الذكي")),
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
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade900),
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
                    padding: EdgeInsets.all(12),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.green : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                        bottomLeft: isUser ? Radius.circular(16) : Radius.circular(0),
                        bottomRight: isUser ? Radius.circular(0) : Radius.circular(16),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 5,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      msg["text"]!,
                      style: TextStyle(
                        color: isUser ? Colors.white : Colors.black87,
                        fontSize: 15,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          if (isThinking)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Tooltip(
                message: "رفع صورة للمحصول لتشخيص الأمراض",
                child: ElevatedButton.icon(
                  onPressed: isThinking ? null : pickAndAnalyzeImage,
                  icon: Icon(Icons.image),
                  label: Text("صورة"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade50,
                    foregroundColor: Colors.blue.shade700,
                  ),
                ),
              ),
              Tooltip(
                message: "تحديد الموقع الجغرافي الحالي",
                child: ElevatedButton.icon(
                  onPressed: isThinking ? null : testLocation,
                  icon: Icon(Icons.location_on),
                  label: Text("موقعي"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade50,
                    foregroundColor: Colors.orange.shade700,
                  ),
                ),
              ),
              Tooltip(
                message: "جلب بيانات الطقس الحالية للموقع",
                child: ElevatedButton.icon(
                  onPressed: isThinking ? null : getWeather,
                  icon: Icon(Icons.cloud),
                  label: Text("طقس"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal.shade50,
                    foregroundColor: Colors.teal.shade700,
                  ),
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
                    enabled: !isThinking,
                    decoration: InputDecoration(
                      hintText: "اسأل المساعد الذكي...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      filled: true,
                      fillColor: Colors.grey.shade100,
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
                    child: CircleAvatar(
                      backgroundColor: Colors.green,
                      child: IconButton(
                        onPressed: isThinking ? null : sendMessage,
                        icon: Icon(Icons.send, color: Colors.white),
                      ),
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