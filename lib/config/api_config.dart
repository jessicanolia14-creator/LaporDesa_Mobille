import 'package:flutter/foundation.dart';

class ApiConfig {
  // Override for a physical device or deployed backend with:
  // flutter run --dart-define=API_BASE_URL=http://192.168.x.x:5000/api/mobile
  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  static String get baseUrl {
    if (_configuredBaseUrl.isNotEmpty) return _configuredBaseUrl;

    if (kIsWeb) {
      return 'http://localhost:5000/api/mobile';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        // localhost on an Android emulator points to the emulator itself.
        return 'http://10.0.2.2:5000/api/mobile';

      default:
        return 'http://localhost:5000/api/mobile';
    }
  }
}
