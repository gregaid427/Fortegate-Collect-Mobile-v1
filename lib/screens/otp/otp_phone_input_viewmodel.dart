// lib/screens/otp/otp_phone_input_viewmodel.dart
import 'package:flutter/material.dart';
import '../../appcore/api/api_service.dart';
import '../../appcore/helpers/storage_helper.dart';
import '../../appcore/helpers/snackbar_helper.dart';
import '../../appcore/viewmodel/base_viewmodel.dart';
import 'otp_view.dart';

class OtpPhoneInputViewModel extends BaseViewModel {
  Future<void> sendOtp({
    required BuildContext context,
    required String countryCode,
    required String phone,
  }) async {
    try {
      await showLoading(message: 'Authenticating...');

      // Get FCM token
      final fcmToken = await StorageHelper.getFCMToken();

      // Call API
      final result = await ApiService.instance.respondent.sendOtp(
        phoneNumber: '$countryCode$phone',
        rawnumber: phone,
        fcmToken: fcmToken!,
      );

      await dismissLoading();

      if (result['success'] == 1) {
        // Save user data
        final respondent = result['respondentId'];
        print(result);
        await StorageHelper.setUser(respondent);
        await StorageHelper.setOtp(result['otp'].toString());
        
        // Save JWT token if returned
        if (result['token'] != null) {
          await ApiService.instance.setToken(result['token']);
        }
        await ApiService.instance.respondent.updateFcmToken(
          userId: respondent['id'],
          fcmToken: fcmToken,
        );
       
        debugPrint('✅ FCM token synced with backend');
        // Navigate to OTP view
        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => OtpView()),
          );
        }
      } else if (result['success'] == 0) {
        if (context.mounted) {
          SnackbarHelper.showError(
            context,
            result['error'] ?? 'Phone number not registered',
          );
        }
      }
    } catch (e) {
      await dismissLoading();
      debugPrint('❌ Send OTP error: $e');
      if (context.mounted) {
        SnackbarHelper.showError(context, 'Failed to send OTP');
      }
    }
  }
}