// lib/screens/otp/otp_viewmodel.dart
import 'package:flutter/material.dart';
import 'package:fortegatecollect/appcore/providers.dart/app_provider.dart';
import 'package:provider/provider.dart';
import '../../appcore/api/api_service.dart';
import '../../appcore/helpers/storage_helper.dart';
import '../../appcore/helpers/snackbar_helper.dart';
import '../../appcore/viewmodel/base_viewmodel.dart';
import '../home/home_view.dart';

class OtpViewModel extends BaseViewModel {
  /// Verify OTP
  Future<void> verifyOtp({
    required BuildContext context,
    required String enteredOtp,
  }) async {
    try {
      // Get stored OTP
      final storedOtp = await StorageHelper.getOtp();

      if (storedOtp == enteredOtp) {
        // OTP is correct - navigate to home
        if (context.mounted) {
          await StorageHelper.setAppStage('Home');
          
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeView(pageId: 0)),
          );
        }
      } else {
        // Wrong OTP
        if (context.mounted) {
          SnackbarHelper.showError(context, 'Wrong PIN');
        }
      }
    } catch (e) {
      debugPrint('❌ Verify OTP error: $e');
      if (context.mounted) {
        SnackbarHelper.showError(context, 'Failed to verify OTP');
      }
    }
  }

  /// Resend OTP
  Future<void> resendOtp({required BuildContext context}) async {
    try {
      final appProvider = context.read<AppProvider>();
      final userId = appProvider.userId;
      final fcmToken = await StorageHelper.getFCMToken() ?? '';

      if (userId == null) {
        if (context.mounted) {
          SnackbarHelper.showError(context, 'User not found');
        }
        return;
      }

      await showLoading(message: 'Resending OTP...');

      final result = await ApiService.instance.respondent.resendOtp(
        userId: userId,
        fcmToken: fcmToken,
      );

      await dismissLoading();

      if (result['success'] == 1) {
        // Update stored OTP
        await StorageHelper.setOtp(result['otp'].toString());

        // Update user data if returned
        if (result['data'] != null) {
          await StorageHelper.setUser(result['data']);
        }

        if (context.mounted) {
          SnackbarHelper.showSuccess(context, 'OTP resent successfully');
        }
      } else {
        if (context.mounted) {
          SnackbarHelper.showError(
            context,
            result['message'] ?? 'Failed to resend OTP',
          );
        }
      }
    } catch (e) {
      await dismissLoading();
      debugPrint('❌ Resend OTP error: $e');
      if (context.mounted) {
        SnackbarHelper.showError(context, 'Failed to resend OTP');
      }
    }
  }
}