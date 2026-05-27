import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const _keyHash = 'password_hash';
  static const _keySalt = 'password_salt';

  static Future<bool> hasPassword() async {
    final sp = await SharedPreferences.getInstance();
    final hash = sp.getString(_keyHash);
    return hash != null && hash.isNotEmpty;
  }

  static Future<bool> verify(String password) async {
    if (password.isEmpty) return false;
    final sp = await SharedPreferences.getInstance();
    final storedHash = sp.getString(_keyHash);
    final salt = sp.getString(_keySalt) ?? '';
    if (storedHash == null) return false;
    final hash = _hash(password, salt);
    return hash == storedHash;
  }

  static Future<void> setPassword(String password) async {
    final sp = await SharedPreferences.getInstance();
    final salt = _generateSalt();
    final hash = _hash(password, salt);
    await sp.setString(_keyHash, hash);
    await sp.setString(_keySalt, salt);
  }

  static Future<void> removePassword() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_keyHash);
    await sp.remove(_keySalt);
  }

  static String _hash(String password, String salt) {
    final bytes = utf8.encode(password + salt);
    return sha256.convert(bytes).toString();
  }

  static String _generateSalt() {
    final now = DateTime.now().microsecondsSinceEpoch;
    return now.toRadixString(36);
  }
}
