import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:jizhang/services/config_service.dart';

void main() {
  group('ConfigService', () {
    tearDown(() {
      ConfigService.resetCache();
      final configPath =
          '${Directory.current.path}${Platform.pathSeparator}config.json';
      if (File(configPath).existsSync()) {
        File(configPath).deleteSync();
      }
    });

    test('returns empty when no key configured', () {
      ConfigService.resetCache();
      expect(ConfigService.apiKey, isEmpty);
    });

    test('reads from config.json file', () {
      ConfigService.resetCache();
      final configPath =
          '${Directory.current.path}${Platform.pathSeparator}config.json';
      final testKey = 'sk-test-key-12345';

      File(configPath).writeAsStringSync(jsonEncode({'api_key': testKey}));

      expect(ConfigService.apiKey, testKey);
    });

    test('isAvailable returns true when key is set', () {
      ConfigService.resetCache();
      final configPath =
          '${Directory.current.path}${Platform.pathSeparator}config.json';
      File(configPath).writeAsStringSync(jsonEncode({'api_key': 'sk-test'}));

      expect(ConfigService.isAvailable, isTrue);
    });

    test('isAvailable returns false when no key', () {
      ConfigService.resetCache();
      expect(ConfigService.isAvailable, isFalse);
    });
  });
}
