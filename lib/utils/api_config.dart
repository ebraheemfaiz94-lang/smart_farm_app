class ApiConfig {
  // Base URLs for different services
  static const String sensorBaseUrl = String.fromEnvironment(
    'SENSOR_API_URL',
    defaultValue: 'http://10.0.2.2:8002',
  );

  static const String backendBaseUrl = String.fromEnvironment(
    'BACKEND_API_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  static const String visionBaseUrl = String.fromEnvironment(
    'VISION_API_URL',
    defaultValue: 'http://127.0.0.1:8002',
  );

  static const String aiPredictUrl = String.fromEnvironment(
    'AI_PREDICT_URL',
    defaultValue: 'http://127.0.0.1:8001/predict',
  );

  static const String plantDiseaseBaseUrl = String.fromEnvironment(
    'PLANT_DISEASE_API_URL',
    defaultValue: 'http://localhost:8000',
  );

  // Security Constants
  static const Duration requestTimeout = Duration(seconds: 30);
  static const int maxUploadSize = 5 * 1024 * 1024; // 5MB

  // Security: Placeholder for Authentication Headers
  static Map<String, String> get authHeaders {
    const String apiKey = String.fromEnvironment('FARM_API_KEY', defaultValue: '');

    return {
      'Content-Type': 'application/json',
      if (apiKey.isNotEmpty) 'Authorization': 'Bearer $apiKey',
      // Request headers should only contain client-to-server information.
      // Response-oriented headers like X-Content-Type-Options are removed from here.
    };
  }

  // Helper to validate response status
  static bool isResponseValid(int statusCode) {
    return statusCode >= 200 && statusCode < 300;
  }
}
