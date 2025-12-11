import 'package:flutter/foundation.dart';

class AppConfig {
  static late final String apiBaseUrl;
  static late final String websocketUrl;
  static late final bool isProduction;
  static late final String appVersion;

  static Future<void> init() async {
    isProduction = kReleaseMode;
    appVersion = '1.0.0';
    
    // Configure based on environment
    if (isProduction) {
      apiBaseUrl = 'https://api.streamfusion.com/v1';
      websocketUrl = 'wss://ws.streamfusion.com';
    } else {
      apiBaseUrl = 'http://localhost:8080/api/v1';
      websocketUrl = 'ws://localhost:8080/ws';
    }
  }

  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration websocketTimeout = Duration(seconds: 10);
  static const int maxRetryAttempts = 3;
}