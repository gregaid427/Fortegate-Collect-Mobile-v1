// lib/screens/onboarding/onboarding_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../appcore/helpers/storage_helper.dart';
import '../../appcore/utils/constants.dart';
import '../otp/otp_phone_input.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({Key? key}) : super(key: key);

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView>
    with SingleTickerProviderStateMixin {
  late final TabController controller;
  int _index = 0;

  final List<Widget> widgets = [
    Image.asset(
      'assets/images/onboard1.jpg',
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
    ),
    Image.asset(
      'assets/images/onboard2.jpg',
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
    ),
    Image.asset(
      'assets/images/onboard3.jpg',
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
    ),
  ];

  @override
  void initState() {
    super.initState();
    StorageHelper.setAppStage('Onboarding');
    controller = TabController(
      length: widgets.length,
      initialIndex: _index,
      vsync: this,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: TabBarView(controller: controller, children: widgets),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.h, vertical: 5.h),
              width: double.infinity,
              color: AppGreen,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(32, 107, 107, 107),
                    ),
                    onPressed: () {
                      if (_index > 0) {
                        setState(() => _index--);
                        controller.animateTo(_index);
                      }
                    },
                    child: const Icon(
                      Icons.navigate_before,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(25.h),
                    child: TabPageSelector(
                      color: const Color.fromARGB(255, 255, 255, 255),
                      controller: controller,
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(32, 107, 107, 107),
                    ),
                    onPressed: () {
                      if (_index == 2) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PhoneInputView(),
                          ),
                        );
                      } else {
                        setState(() => _index++);
                        controller.animateTo(_index);
                      }
                    },
                    child: const Icon(
                      Icons.navigate_next,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}