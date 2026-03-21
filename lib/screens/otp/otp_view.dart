// lib/screens/otp/otp_view.dart
import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fortegatecollect/appcore/providers.dart/app_provider.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import '../../appcore/helpers/storage_helper.dart';
import '../../appcore/helpers/snackbar_helper.dart';
import '../../appcore/service/fcm_service.dart';
import '../../appcore/utils/constants.dart';
import '../home/home_view.dart';
import 'otp_phone_input.dart';
import 'otp_viewmodel.dart';

class OtpView extends StatefulWidget {
  const OtpView({Key? key}) : super(key: key);

  @override
  State<OtpView> createState() => _OtpViewState();
}

class _OtpViewState extends State<OtpView> {
  final OtpViewModel _viewModel = OtpViewModel();
  final TextEditingController otpController = TextEditingController();

  Timer? _timer;
  int _secondsLeft = 90;

  @override
  void initState() {
    super.initState();
    StorageHelper.setAppStage('Otpcode');
    _startTimer();
    _initializeUser();
    _initFCMForGuest();
  }

  Future<void> _initializeUser() async {
    final appProvider = context.read<AppProvider>();
    await appProvider.loadUser();
  }

  Future<void> _initFCMForGuest() async {
    try {
      await FCMService.instance.initWithoutUser();
      debugPrint('✅ FCM initialized (guest mode)');
    } catch (e) {
      debugPrint('⚠️ FCM init failed (guest): $e');
    }
  }

  void _startTimer() {
    _secondsLeft = 90;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft == 0) {
        timer.cancel();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
        return Scaffold(
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/otp.png"),
                fit: BoxFit.cover,
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back button
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: AppGreen,
                          ),
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PhoneInputView(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 10.sp),

                    // Logo
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/fgc1.png',
                          width: 220.w,
                          fit: BoxFit.contain,
                        ),
                      ],
                    ),
                    const Spacer(),

                    // OTP Input
                    Center(
                      child: Column(
                        children: [
                          Align(
                            alignment: Alignment.topLeft,
                            child: Text(
                              "enter_code".tr(),
                              textAlign: TextAlign.start,
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppGreen,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                          SizedBox(height: 30.h),

                          // Pinput
                          Pinput(
                            length: 5,
                            controller: otpController,
                            showCursor: true,
                            onCompleted: (pin) async {
                              await _viewModel.verifyOtp(
                                context: context,
                                enteredOtp: pin,
                              );
                            },
                          ),
                          SizedBox(height: 20.h),

                          // Resend OTP
                          _secondsLeft > 0
                              ? Text(
                                  "${"resendcode".tr()} $_secondsLeft ${"seconds".tr()}",
                                  style: TextStyle(fontSize: 14.sp),
                                )
                              : Column(
                                  children: [
                                    Text(
                                      "didnt_receive".tr(),
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: AppGreen,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: _viewModel.busy
                                          ? null
                                          : () async {
                                              await _viewModel.resendOtp(
                                                context: context,
                                              );
                                              _startTimer();
                                            },
                                      child: Text(
                                        "resend".tr(),
                                        style: TextStyle(fontSize: 14.sp),
                                      ),
                                    ),
                                  ],
                                ),
                        ],
                      ),
                    ),
                    const Spacer(flex: 2),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}