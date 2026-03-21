// lib/screens/otp/otp_phone_input.dart
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import '../../appcore/utils/constants.dart';
import '../../appcore/helpers/storage_helper.dart';
import 'otp_phone_input_viewmodel.dart';

class PhoneInputView extends StatefulWidget {
  const PhoneInputView({Key? key}) : super(key: key);

  @override
  State<PhoneInputView> createState() => _PhoneInputViewState();
}

class _PhoneInputViewState extends State<PhoneInputView> {
  final OtpPhoneInputViewModel _viewModel = OtpPhoneInputViewModel();
  String? _countryCode;
  String? _phoneNumber;

  @override
  void initState() {
    super.initState();
    StorageHelper.setAppStage('Otpinput');
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
        return SafeArea(
          child: Scaffold(
            extendBodyBehindAppBar: false,
            appBar: AppBar(
              backgroundColor: Colors.white,
              automaticallyImplyLeading: false,
            ),
            body: Stack(
              children: [
                // Background
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/otp.png',
                    fit: BoxFit.cover,
                  ),
                ),

                // Logo
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: EdgeInsets.only(top: 0.h),
                    child: Image.asset(
                      'assets/images/fgc1.png',
                      width: 220.w,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                // Form
                Align(
                  alignment: Alignment.center,
                  child: Padding(
                    padding: EdgeInsets.all(20.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "get_started".tr(),
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w400,
                            color: AppGreen,
                          ),
                        ),
                        SizedBox(height: 20.h),

                        // Phone input
                        IntlPhoneField(
                          decoration: InputDecoration(
                            labelText: "phone_number".tr(),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                          ),
                          initialCountryCode: 'GH',
                          onCountryChanged: (country) {
                            setState(() {
                              _countryCode = country.dialCode;
                            });
                            StorageHelper.setCountry(country.name);
                          },
                          onChanged: (phone) {
                            setState(() {
                              _countryCode = phone.countryCode;
                              _phoneNumber = phone.number;
                            });
                          },
                        ),

                        SizedBox(height: 10.h),

                        // Language selector
                        _LanguageSelector(),
                        
                        SizedBox(height: 10.h),

                        // Proceed button
                        SizedBox(
                          width: double.infinity,
                          height: 40.h,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppGreen,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            onPressed: _viewModel.busy
                                ? null
                                : () async {
                                    if (_phoneNumber == null ||
                                        _phoneNumber!.trim().isEmpty) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text('phone_not_empty'.tr()),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                      return;
                                    }

                                    await _viewModel.sendOtp(
                                      context: context,
                                      countryCode: _countryCode ?? '',
                                      phone: _phoneNumber!,
                                    );
                                  },
                            child: _viewModel.busy
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(context.tr('proceed')),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LanguageSelector extends StatefulWidget {
  @override
  State<_LanguageSelector> createState() => _LanguageSelectorState();
}

class _LanguageSelectorState extends State<_LanguageSelector> {
  String _selected = "English";

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final currentLocale = context.locale.languageCode;
    _selected = currentLocale == "fr" ? "French" : "English";
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'language'.tr(),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 20),
        DropdownButton<String>(
          value: _selected,
          style: const TextStyle(fontSize: 15, color: Colors.black87),
          items: [
            DropdownMenuItem(value: "English", child: Text("english".tr())),
            DropdownMenuItem(value: "French", child: Text("french".tr())),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() => _selected = value);
              
              // Apply locale
              context.setLocale(
                value == "French" ? const Locale('fr') : const Locale('en'),
              );
              
              // Store language
              StorageHelper.setLanguage(value);
            }
          },
        ),
      ],
    );
  }
}