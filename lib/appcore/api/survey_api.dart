// lib/appcore/api/endpoints/survey_api.dart
import 'package:dio/dio.dart';

class SurveyApi {
  final Dio _dio;

  SurveyApi(this._dio);

  /// Get all surveys
  Future<Map<String, dynamic>> getList() async {
    try {
      final response = await _dio.get('/surveys/');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// Get survey by ID
  Future<Map<String, dynamic>> getById(String surveyId) async {
    try {
      final response = await _dio.get('/surveys/$surveyId');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// Sync surveys from LimeSurvey
  Future<Map<String, dynamic>> sync() async {
    try {
      final response = await _dio.get('/surveys/sync');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }
}