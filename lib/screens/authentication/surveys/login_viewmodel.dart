// lib/screens/authentication/login_viewmodel.dart
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:fortegatecollect/appcore/helpers/snackbar_helper.dart';
import 'package:fortegatecollect/appcore/helpers/storage_helper.dart';
import 'package:fortegatecollect/appcore/viewmodel/base_viewmodel.dart';
import 'package:fortegatecollect/screens/home/home_view.dart';

class LoginViewModel extends BaseViewModel {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final Dio _dio = Dio();

  /// Handle login button press
  Future<void> onLoginPressed(BuildContext context) async {
    final username = usernameController.text.trim();
    final password = passwordController.text.trim();

    // Validation
    if (username.isEmpty || password.isEmpty) {
      setError("Please enter both username and password");
      return;
    }

    try {
      await showLoading(message: 'Authenticating...');

      // Authenticate with LimeSurvey RemoteControl API
      final sessionKey = await _authenticateUser(username, password);

      await dismissLoading();

      if (sessionKey != null) {
        // Store session key
        await StorageHelper.setOtp(sessionKey); // Or create separate method
        await StorageHelper.setAppStage('Home');

        if (context.mounted) {
          SnackbarHelper.showSuccess(context, 'Login successful!');
          
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const HomeView(pageId: 0),
            ),
          );
        }
      } else {
        setError("Authentication failed. Please check your credentials.");
      }
    } catch (e) {
      await dismissLoading();
      debugPrint('❌ Login error: $e');
      setError("Login failed. Please try again.");
    }
  }

  /// Authenticate user with LimeSurvey API
  Future<String?> _authenticateUser(String username, String password) async {
    final url = 'http://136.244.77.140:4084/index.php?r=admin/remotecontrol';

    final data = {
      "method": "get_session_key",
      "params": [username, password],
      "id": "1",
    };

    try {
      final response = await _dio.post(
        url,
        options: Options(headers: {"Content-Type": "application/json"}),
        data: jsonEncode(data),
      );

      if (response.statusCode == 200) {
        final responseData = response.data;

        if (responseData['result'] != null) {
          // Success - return session key
          return responseData['result'];
        } else if (responseData['error'] != null) {
          // Error from API
          debugPrint('❌ API Error: ${responseData['error']['message']}');
          return null;
        }
      } else {
        debugPrint('❌ Server error: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('❌ Exception: $e');
      return null;
    }

    return null;
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
  }
}