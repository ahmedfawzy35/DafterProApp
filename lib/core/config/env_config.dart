import 'dart:io';
import 'package:flutter/foundation.dart';

enum Environment { dev, staging, prod }

class EnvConfig {
  static Environment _currentEnv = Environment.dev;

  static Environment get currentEnv => _currentEnv;

  static void setEnvironment(Environment env) {
    _currentEnv = env;
  }

  static String get baseUrl {
    switch (_currentEnv) {
      case Environment.dev:
        if (kIsWeb) return 'https://localhost:7199';
        if (Platform.isAndroid) return 'https://10.0.2.2:7199';
        // For iOS simulator, Windows, Linux, and macOS desktop testing
        return 'https://localhost:7199'; 
        // NOTE: If testing on a physical cross-network device, replace 'localhost' with your dev machine's actual IPv4 address.
      case Environment.staging:
        return 'https://staging.dafterpro.com';
      case Environment.prod:
        return 'https://api.dafterpro.com';
    }
  }
}
