// lib/screens/landing/landing_view.dart
import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fortegatecollect/appcore/providers.dart/app_provider.dart';
import 'package:provider/provider.dart';
import '../../appcore/utils/constants.dart';
import 'landing_viewmodel.dart';

class LandingView extends StatefulWidget {
  const LandingView({Key? key}) : super(key: key);

  @override
  State<LandingView> createState() => _LandingViewState();
}

class _LandingViewState extends State<LandingView> {
  final LandingViewModel _viewModel = LandingViewModel();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final appProvider = context.read<AppProvider>();
    if (appProvider.userId != null) {
      await appProvider.fetchSurveys();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        return Scaffold(
          body: DecoratedBox(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/landingbg.jpg"),
                fit: BoxFit.cover,
              ),
            ),
            child: Column(
              children: [
                Expanded(
                  flex: 2,
                  child: _buildHeader(appProvider),
                ),
                Expanded(
                  flex: 2,
                  child: _buildStatsCard(appProvider),
                ),
                Expanded(
                  flex: 2,
                  child: _buildRecentSurveys(appProvider),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(AppProvider appProvider) {
    return Padding(
      padding: EdgeInsets.only(left: 30.h, top: 30.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: AppGreen,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(50),
              child: CircleAvatar(
                radius: 50.r,
                backgroundImage: const AssetImage("assets/images/usericon.png"),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appProvider.name ?? 'User',
                  style: TextStyle(
                    fontSize: 19.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  overflow: TextOverflow.visible,
                  softWrap: true,
                ),
                SizedBox(height: 6.h),
                Wrap(
                  spacing: 4,
                  children: [
                    Text(
                      'ranking'.tr(),
                      style: TextStyle(fontSize: 12.sp, color: Colors.white),
                    ),
                    Text(
                      'Field Auditor',
                      style: TextStyle(fontSize: 12.sp, color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(AppProvider appProvider) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(6)),
          boxShadow: [
            BoxShadow(
              color: Color.fromARGB(34, 0, 0, 0),
              blurRadius: 10,
              spreadRadius: 1,
              offset: Offset(0, 5),
            ),
          ],
        ),
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatRow('total_surveys'.tr(), appProvider.totalSurveys),
              const Divider(color: Color.fromARGB(68, 158, 158, 158)),
              _buildStatRow('ongoing_surveys'.tr(), appProvider.ongoingCount),
              const Divider(color: Color.fromARGB(68, 158, 158, 158)),
              _buildStatRow(
                  'completed_surveys'.tr(), appProvider.completedSurveys.length),
              const Divider(color: Color.fromARGB(68, 158, 158, 158)),
              _buildStatRow('new_surveys'.tr(), appProvider.newCount),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, int value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: AppGreen,
          ),
        ),
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: AppGreen,
          ),
        ),
      ],
    );
  }

  Widget _buildRecentSurveys(AppProvider appProvider) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 10.h, 24.w, 0),
      child: Container(
        decoration: const BoxDecoration(
          color: Color.fromARGB(255, 247, 241, 241),
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'recent_surveys'.tr(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(0),
                  shrinkWrap: true,
                  itemCount: appProvider.allSurveys.length,
                  itemBuilder: (context, index) {
                    final survey = appProvider.allSurveys[index];
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5.0),
                          child: Row(
                            children: [
                              const SizedBox(width: 10),
                              Expanded(
                                child: Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: AppGreen,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        (survey["name"] != null &&
                                                survey["name"].length > 30)
                                            ? survey["name"].substring(0, 30) +
                                                "..."
                                            : survey["name"] ?? "",
                                        style: const TextStyle(
                                          fontSize: 15,
                                          color: AppGreen,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(
                          color: Color.fromARGB(68, 158, 158, 158),
                          height: 1,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}