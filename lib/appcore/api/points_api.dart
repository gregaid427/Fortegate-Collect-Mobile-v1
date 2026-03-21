// lib/appcore/api/endpoints/point_api.dart
import 'package:dio/dio.dart';

class PointApi {
  final Dio _dio;

  PointApi(this._dio);

  /// Create point request
  Future<Map<String, dynamic>> createRequest(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/point/create', data: data);
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// Get point requests list
  Future<Map<String, dynamic>> getList() async {
    try {
      final response = await _dio.get('/point/list');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }
}