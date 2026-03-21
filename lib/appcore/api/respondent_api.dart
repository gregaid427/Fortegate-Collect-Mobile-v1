// lib/appcore/api/endpoints/respondent_api.dart
import 'package:dio/dio.dart';

class RespondentApi {
  final Dio _dio;

  RespondentApi(this._dio);

  /// Send OTP (Collect)
  Future<Map<String, dynamic>> sendOtp({
    required String phoneNumber,
    required String rawnumber,
    required String fcmToken,
  }) async {
    try {
      final response = await _dio.post('/respondents/send-otp', data: {
        'phoneNumber': phoneNumber,
        'rawnumber': rawnumber,
        'token': fcmToken,
      });
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// Resend OTP
  Future<Map<String, dynamic>> resendOtp({
    required String userId,
    required String fcmToken,
  }) async {
    try {
      final response = await _dio.post('/respondents/resendotp', data: {
        'userId': userId,
        'type': 2, // Collect type
        'token': fcmToken,
      });
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// Create Collect Member (Signup)
  Future<Map<String, dynamic>> signup({
    required String name,
    required String email,
    required String phone,
    required String fcmToken,
  }) async {
    try {
      final response = await _dio.post('/respondents/collectmember', data: {
        'name': name,
        'email': email,
        'phone': phone,
        'token': fcmToken,
      });
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// Update Profile
  Future<Map<String, dynamic>> updateProfile({
    required String userId,
    required String name,
    required String email,
    required String phone,
  }) async {
    try {
      final response = await _dio.patch(
        '/respondents/$userId/collectmember',
        data: {'name': name, 'email': email, 'phone': phone},
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// Get all surveys (synced)
  Future<Map<String, dynamic>> allSurveys(String userId) async {
    try {
      final response = await _dio.get('/respondents/getallsurveysynced/$userId');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// Get stats
  Future<Map<String, dynamic>> getStats(String userId) async {
    try {
      final response = await _dio.get('/respondents/collectstats/$userId');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// Sync and update points
  Future<Map<String, dynamic>> syncPoints(String userId) async {
    try {
      final response = await _dio.post('/respondents/altsyncupdatepoint', data: {
        'respondentId': userId,
      });
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// Update FCM token
  Future<Map<String, dynamic>> updateFcmToken({
    required String userId,
    required String fcmToken,
  }) async {
    try {
      final response = await _dio.post(
        '/respondents/fcmstoretokenalt/$userId',
        data: {'fcm_token': fcmToken},
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }
}