import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

class ConfigService {
  static String? _cachedKey;

  static String get apiKey {
    if (_cachedKey != null) return _cachedKey!;

    // Priority 1: Environment variable (desktop)
    final envKey = Platform.environment['YUEHUA_API_KEY'];
    if (envKey != null && envKey.isNotEmpty) {
      _cachedKey = envKey;
      return envKey;
    }

    // Priority 2: Config file bundled as asset (mobile & desktop)
    _cachedKey = _loadKeyFromAsset();
    if (_cachedKey != null && _cachedKey!.isNotEmpty) return _cachedKey!;

    // Priority 3: Config file next to the executable (desktop fallback)
    try {
      final configPath =
          '${Directory.current.path}${Platform.pathSeparator}config.json';
      final file = File(configPath);
      if (file.existsSync()) {
        final json = jsonDecode(file.readAsStringSync());
        if (json['api_key'] is String && (json['api_key'] as String).isNotEmpty) {
          _cachedKey = json['api_key'];
          return _cachedKey!;
        }
      }
    } catch (_) {}

    // Priority 4: Hardcoded fallback (development only)
    const fallback = String.fromEnvironment('YUEHUA_API_KEY');
    if (fallback.isNotEmpty) {
      _cachedKey = fallback;
      return fallback;
    }

    return '';
  }

  static String? _loadKeyFromAsset() {
    try {
      final jsonStr = rootBundle.loadString('config.json') as String?;
      if (jsonStr != null) {
        final json = jsonDecode(jsonStr);
        if (json['api_key'] is String && (json['api_key'] as String).isNotEmpty) {
          return json['api_key'];
        }
      }
    } catch (_) {}
    return null;
  }

  static bool get isAvailable => apiKey.isNotEmpty;

  /// Reset cached key (for testing only).
  @visibleForTesting
  static void resetCache() => _cachedKey = null;
}
