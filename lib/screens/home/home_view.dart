// lib/screens/home/home_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:fortegatecollect/appcore/providers.dart/app_provider.dart';
import 'package:provider/provider.dart';
import '../../appcore/helpers/storage_helper.dart';
import '../../appcore/service/fcm_service.dart';
import '../../appcore/utils/constants.dart';
import '../landing/landing_view.dart';
import '../surveys/surveys_view.dart';
import '../points/points_view.dart';
import '../settings/settings_view.dart';

class HomeView extends StatefulWidget {
  final int pageId;

  const HomeView({Key? key, required this.pageId}) : super(key: key);

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late int _pageIndex;
  bool _fcmInitialized = false;

  @override
  void initState() {
    super.initState();
    EasyLoading.dismiss();
    _pageIndex = widget.pageId;
    StorageHelper.setAppStage('Home');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_fcmInitialized) return;
    _fcmInitialized = true;

    _initFCM();
  }

  Future<void> _initFCM() async {
    try {
      final appProvider = context.read<AppProvider>();
      final userId = appProvider.userId;
      final apiToken = appProvider.fcmToken;

      if (userId != null) {
        await FCMService.instance.initWithUser(
          userId: userId,
          apiToken: apiToken,
        );
        debugPrint('✅ FCM initialized with userId: $userId');
      }
    } catch (e, s) {
      debugPrint('❌ Error initializing FCM: $e');
      debugPrint('$s');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pageIndex == 0
          ? const LandingView()
          : _pageIndex == 1
              ? const SurveysView()
              : _pageIndex == 2
                  ? const PointsView()
                  : const SettingsView(),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Container(
          height: 60,
          decoration: const BoxDecoration(
            color: Color.fromARGB(125, 192, 191, 191),
            borderRadius: BorderRadius.all(Radius.circular(100)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavButton(0, Icons.home_filled),
              _buildNavButton(1, Icons.pie_chart),
              _buildNavButton(2, Icons.stars_rounded),
              _buildNavButton(3, Icons.person_2_rounded),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavButton(int index, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(0),
      decoration: BoxDecoration(
        color: _pageIndex == index
            ? const Color.fromARGB(255, 255, 255, 255)
            : const Color.fromARGB(0, 0, 0, 0),
        borderRadius: const BorderRadius.all(Radius.circular(100)),
      ),
      child: IconButton(
        color: AppGreen,
        enableFeedback: false,
        onPressed: () {
          setState(() => _pageIndex = index);
        },
        icon: Icon(icon, color: AppGreen, size: 29),
      ),
    );
  }
}