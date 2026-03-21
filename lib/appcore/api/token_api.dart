// lib/appcore/api/endpoints/token_api.dart
import 'package:dio/dio.dart';

class TokenApi {
  final Dio _dio;

  TokenApi(this._dio);

  /// Assign token to user for survey
  Future<Map<String, dynamic>> assign({
    required String respondentId,
    required String surveyId,
    required String firstname,
    required String email,
  }) async {
    try {
      final response = await _dio.post('/tokens/assign', data: {
        'respondentId': respondentId,
        'surveyId': surveyId,
        'firstname': firstname,
        'lastname': ' ',
        'email': email,
      });
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// Get token
  Future<Map<String, dynamic>> getToken({
    required String respondentId,
    required String surveyId,
  }) async {
    try {
      final response = await _dio.get('/tokens/$respondentId/$surveyId');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }
}