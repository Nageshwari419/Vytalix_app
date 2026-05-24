import 'package:flutter/foundation.dart';

class AppConstants {
  static const String appName = 'Vytalix';
  
  // Use localhost for Web, 10.0.2.2 for Emulator, or specific IP for physical device
  static const String baseUrl = kIsWeb ? 'http://localhost:4000' : 'http://10.108.134.232:4000';
  static const String apiBaseUrl = '$baseUrl/api';
  
  // Asset Paths
  static const String logoPath = 'assets/images/logo.png';
  static const String heroImagePath = 'assets/images/hero-wellness.jpg';
}