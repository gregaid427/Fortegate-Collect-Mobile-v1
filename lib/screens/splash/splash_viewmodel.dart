// lib/screens/splash/splash_viewmodel.dart
import 'package:flutter/material.dart';
import 'package:fortegatecollect/screens/onbarding/onboard_view.dart';
import '../../appcore/config/appconfig.dart';
import '../../appcore/helpers/storage_helper.dart';
import '../../appcore/viewmodel/base_viewmodel.dart';
import '../otp/otp_phone_input.dart';
import '../otp/otp_view.dart';
import '../home/home_view.dart';

class SplashViewModel extends BaseViewModel {
  Future<void> navigate(BuildContext context) async {
    try {
      final stage = await StorageHelper.getAppStage();
      debugPrint('📱 App stage: $stage');

      if (!context.mounted) return;

      // Navigate based on stage
      switch (stage) {
        case 'Onboarding':
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const OnboardingView()),
          );
          break;
        case 'Otpinput':
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const PhoneInputView()),
          );
          break;
        case 'Otpcode':
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => OtpView()),
          );
          break;
        case 'Home':
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeView(pageId: 0)),
          );
          break;
        default:
          // First time - show onboarding
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const OnboardingView()),
          );
      }
    } catch (e) {
      debugPrint('❌ Navigation error: $e');
      // Fallback to onboarding
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OnboardingView()),
        );
      }
    }
  }
}