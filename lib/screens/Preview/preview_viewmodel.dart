// lib/screens/preview/preview_viewmodel.dart
import 'package:flutter/material.dart';
import 'package:fortegatecollect/appcore/providers.dart/app_provider.dart';
import 'package:provider/provider.dart';
import '../../appcore/api/api_service.dart';
import '../../appcore/helpers/snackbar_helper.dart';
import '../../appcore/viewmodel/base_viewmodel.dart';
import '../webview/webview_view.dart';

class PreviewViewModel extends BaseViewModel {
  /// Check if user has token, if not get one, then navigate to webview
  Future<void> checkToken(
    dynamic surveyId,
    dynamic token,
    BuildContext context,
  ) async {
    final appProvider = context.read<AppProvider>();
    final name = appProvider.name;
    final userId = appProvider.userId;
    final email = appProvider.email;

    // Check if token exists
    if (token == null) {
      // Validate email
      if (email == null || !_isValidEmail(email)) {
        if (context.mounted) {
          SnackbarHelper.showError(context, 'Invalid email address');
        }
        return;
      }

      try {
        await showLoading(message: 'Getting survey token...');

        // Get token from API
        final result = await ApiService.instance.token.assign(
          respondentId: userId!,
          surveyId: surveyId.toString(),
          firstname: name ?? '',
          email: email,
        );

        await dismissLoading();

        if (result['success'] == true || result['token'] != null) {
          // Navigate to webview with token
          if (context.mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SurveyWebView(
                  surveyid: surveyId,
                  token: result['token'],
                ),
              ),
            );
          }
        } else {
          if (context.mounted) {
            SnackbarHelper.showError(
              context,
              'Failed to get survey token. Please try again.',
            );
          }
        }
      } catch (e) {
        await dismissLoading();
        debugPrint('❌ Get token error: $e');
        if (context.mounted) {
          SnackbarHelper.showError(context, 'System error occurred');
        }
      }
    } else {
      // Token exists - navigate directly
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SurveyWebView(
              surveyid: surveyId,
              token: token,
            ),
          ),
        );
      }
    }
  }

  /// Validate email format
  bool _isValidEmail(String email) {
    final RegExp emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }
}