// lib/appcore/api/api_service.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:fortegatecollect/appcore/api/points_api.dart';
import 'package:fortegatecollect/appcore/api/respondent_api.dart';
import 'package:fortegatecollect/appcore/api/survey_api.dart';
import 'package:fortegatecollect/appcore/api/token_api.dart';
import '../helpers/storage_helper.dart';
import '../utils/encryption_utils.dart';


class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  late Dio _dio;
  late RespondentApi respondent;
  late SurveyApi survey;
  late TokenApi token;
  late PointApi point;

  bool _initialized = false;

  /// Initialize API service (load JWT token from storage)
  Future<void> init() async {
    if (_initialized) return;

    final baseUrl = dotenv.env['BASE_URL']!;
    
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 8),
      headers: {'Content-Type': 'application/json'},
    ));

    // Add encryption interceptor
    _dio.interceptors.add(_EncryptionInterceptor());

    // Add JWT interceptor
    _dio.interceptors.add(_JwtInterceptor());

    // Initialize endpoint classes
    respondent = RespondentApi(_dio);
    survey = SurveyApi(_dio);
    token = TokenApi(_dio);
    point = PointApi(_dio);

    _initialized = true;
    debugPrint('✅ ApiService initialized');
  }

  /// Update JWT token after login
  Future<void> setToken(String token) async {
    await StorageHelper.setToken(token);
    debugPrint('✅ JWT token updated');
  }
}

// ═══════════════════════════════════════════════════════════
// ENCRYPTION INTERCEPTOR
// ═══════════════════════════════════════════════════════════

class _EncryptionInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Encrypt request body
    if (options.data != null && options.data is Map<String, dynamic>) {
      final encryptedData = EncryptionUtils.encrypt(options.data);
      options.data = {'data': encryptedData};
      debugPrint('🔐 Request encrypted');
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Decrypt response
    if (response.data != null && response.data is Map) {
      if (response.data.containsKey('data') && 
          response.data['data'] is String &&
          response.headers.value('x-encrypted') == 'true') {
        try {
          final decrypted = EncryptionUtils.decrypt(response.data['data']);
          response.data = decrypted;
          debugPrint('🔓 Response decrypted');
        } catch (e) {
          debugPrint('⚠️ Decryption failed: $e');
        }
      }
    }
    handler.next(response);
  }
}

// ═══════════════════════════════════════════════════════════
// JWT INTERCEPTOR
// ═══════════════════════════════════════════════════════════

class _JwtInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Add JWT token to headers
    final token = await StorageHelper.getToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
      debugPrint('🔑 JWT added to request');
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      debugPrint('⚠️ Unauthorized - clearing token');
      StorageHelper.clearToken();
    }
    handler.next(err);
  }
}