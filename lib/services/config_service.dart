import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

class ConfigService {
  static String? _cachedKey;

  static String get apiKey {
    if (_cachedKey != null) return _cachedKey!;

    // Priority 1: Environment variable
    final envKey = Platform.environment['YUEHUA_API_KEY'];
    if (envKey != null && envKey.isNotEmpty) {
      _cachedKey = envKey;
      return envKey;
    }

    // Priority 2: Config file next to the executable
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

    // Priority 3: Hardcoded fallback (development only)
    const fallback = String.fromEnvironment('YUEHUA_API_KEY');
    if (fallback.isNotEmpty) {
      _cachedKey = fallback;
      return fallback;
    }

    return '';
  }

  static bool get isAvailable => apiKey.isNotEmpty;

  /// Reset cached key (for testing only).
  @visibleForTesting
  static void resetCache() => _cachedKey = null;
}
