// lib/appcore/helpers/storage_helper.dart
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageHelper {
  static const _storage = FlutterSecureStorage();

  // ═══════════════════════════════════════════════════════════
  // JWT TOKEN
  // ═══════════════════════════════════════════════════════════

  static Future<void> setToken(String token) async {
    await _storage.write(key: 'jwt_token', value: token);
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: 'jwt_token');
  }

  static Future<void> clearToken() async {
    await _storage.delete(key: 'jwt_token');
  }

  // ═══════════════════════════════════════════════════════════
  // USER DATA
  // ═══════════════════════════════════════════════════════════

  static Future<void> setUser(Map<String, dynamic> user) async {
    await _storage.write(key: 'User', value: jsonEncode(user));
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final userJson = await _storage.read(key: 'User');
    if (userJson == null) return null;
    return jsonDecode(userJson);
  }

  static Future<void> clearUser() async {
    await _storage.delete(key: 'User');
  }

  // ═══════════════════════════════════════════════════════════
  // APP STAGE
  // ═══════════════════════════════════════════════════════════

  static Future<void> setAppStage(String stage) async {
    await _storage.write(key: 'AppStage', value: stage);
  }

  static Future<String?> getAppStage() async {
    return await _storage.read(key: 'AppStage');
  }

  static Future<void> clearAppStage() async {
    await _storage.delete(key: 'AppStage');
  }

  // ═══════════════════════════════════════════════════════════
  // FCM TOKEN
  // ═══════════════════════════════════════════════════════════

  static Future<void> setFCMToken(String token) async {
    await _storage.write(key: 'fcm_token', value: token);
  }

  static Future<String?> getFCMToken() async {
    return await _storage.read(key: 'fcm_token');
  }

  // ═══════════════════════════════════════════════════════════
  // OTP & PHONE
  // ═══════════════════════════════════════════════════════════

  static Future<void> setOtp(String otp) async {
    await _storage.write(key: 'otp', value: otp);
  }

  static Future<String?> getOtp() async {
    return await _storage.read(key: 'otp');
  }

  static Future<void> setPhone(String phone) async {
    await _storage.write(key: 'phone', value: phone);
  }

  static Future<String?> phone() async {
    return await _storage.read(key: 'phone');
  }

  // ═══════════════════════════════════════════════════════════
  // LANGUAGE & COUNTRY
  // ═══════════════════════════════════════════════════════════

  static Future<void> setLanguage(String language) async {
    await _storage.write(key: 'language', value: language);
  }

  static Future<String?> getLanguage() async {
    return await _storage.read(key: 'language');
  }

  static Future<void> setCountry(String country) async {
    await _storage.write(key: 'country', value: country);
  }

  static Future<String?> getCountry() async {
    return await _storage.read(key: 'country') ?? 'Ghana';
  }

  // ═══════════════════════════════════════════════════════════
  // CLEAR ALL
  // ═══════════════════════════════════════════════════════════

  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}