// ignore_for_file: prefer_const_constructors

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fortegatecollect/appcore/providers.dart/app_provider.dart' show AppProvider;
import 'package:fortegatecollect/screens/Preview/preview_view.dart';
import 'package:fortegatecollect/screens/surveys/surveys_viewmodel.dart';
import 'package:fortegatecollect/screens/webview/webview_view.dart';
import 'package:provider/provider.dart';
import 'package:stacked/stacked.dart';

import '../../appcore/utils/constants.dart';
import '../../appcore/utils/pagetransitions.dart';

class SurveysView extends StatefulWidget {
  const SurveysView({super.key});

  @override
  State<SurveysView> createState() => _SurveysViewState();
}

class _SurveysViewState extends State<SurveysView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<Tab> myTabs = <Tab>[
    Tab(text: 'ongoing'.tr()),
    Tab(text: 'new'.tr()),
    Tab(text: 'completed'.tr()),
  ];

  SurveysViewModel surveysViewModel = SurveysViewModel();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(vsync: this, length: myTabs.length);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProviderValue = context.watch<AppProvider?>();

    return ViewModelBuilder<SurveysViewModel>.reactive(
      viewModelBuilder: () => SurveysViewModel(),
      builder: (context, model, child) => Scaffold(
        body: Column(
          children: [
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(8.sp),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children:  [
                    // Padding(
                    //   padding:
                    //       const EdgeInsets.symmetric(vertical: 15.0),
                    //   child: Align(
                    //       alignment: Alignment.topLeft,
                    //       child: InkWell(
                    //           onTap: () {
                    //             Navigator.pop(context);
                    //           },
                    //           child: Icon(
                    //               CupertinoIcons.arrow_left_circle))),
                    // ),

                    // SizedBox(height: 60),
                    Center(
                      child: Text(
                        'surveys'.tr(),
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: AppGreen,
                        ),
                      ),
                    ),
                    SizedBox(height: 20.sp),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 7,
              child: Column(
                children: <Widget>[
                  TabBar(
                    isScrollable: false,
                    controller: _tabController,
                    tabs: myTabs,
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: <Widget>[
                        PanelsSurveys(apiData: userProviderValue?.ongoingSurveys),
                        PendingSurveys(
                          apiData: userProviderValue!.newSurveys,
                        ),
                        CompletedSurveys(
                          apiData: userProviderValue?.completedSurveys,
                        ),
                      ],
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

class PendingSurveys extends StatelessWidget {
  const PendingSurveys({super.key, required this.apiData});

  final List apiData;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<SurveysViewModel>.reactive(
      viewModelBuilder: () => SurveysViewModel(),
      builder: (context, model, child) => Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 7),
          child: RefreshIndicator(
            onRefresh: () async => model.callAllsurveys(context),
            child: apiData.isEmpty
                ? ListView(
                    children:  [
                      SizedBox(
                        height: 400, // ensures scroll area
                        child: Center(
                          child: Text(
                            //"No surveys available",
                            "no_new_surveys".tr(),
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: EdgeInsets.symmetric(vertical: 5.sp),
                    itemCount: apiData.length,
                    itemBuilder: (BuildContext context, int index) {
                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            SlideTransition2(
                              PreviewView(surveyinfo: apiData[index]),
                            ),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 41, 147, 247),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          padding: EdgeInsets.all(15.sp),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 🔹 Top section (icon + name + note + date)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.bar_chart,
                                        color: Colors.white,
                                        size: 30.sp,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              apiData[index]['name'],
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              apiData[index]['note'] ?? 'n/a',
                                              style: const TextStyle(
                                                fontSize: 10,
                                                color: Colors.white,
                                              ),
                                            ),
                                            Text(
                                              apiData[index]['startdate'] !=
                                                      null
                                                  ? 'date'.tr()+' : ${apiData[index]['startdate']}'
                                                  : 'date'.tr()+' n/a',
                                              style: const TextStyle(
                                                fontSize: 10,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Align(
                                        child: Icon(
                                          Icons.chevron_right,
                                          color: Colors.white,
                                          size: 30.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 1),
                                    child: Divider(
                                      color: Colors.white,
                                      thickness: 1,
                                    ),
                                  ),
                                ],
                              ),

                              // 🔹 Bottom section (remaining text/info)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'total_response_needed'.tr(),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        (apiData[index]['expected_responses'] ??
                                                'n/a')
                                            .toString(),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,

                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'completed_responses'.tr(),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        (apiData[index]['responses_count'] ??
                                                'n/a')
                                            .toString(),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,

                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'remaining_responses'.tr(),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        (apiData[index]['remaining_responses'] ??
                                                'n/a')
                                            .toString(),
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,

                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class CompletedSurveys extends StatelessWidget {
  final dynamic apiData;

  const CompletedSurveys({super.key, required this.apiData});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<SurveysViewModel>.reactive(
      viewModelBuilder: () => SurveysViewModel(),
      builder: (context, model, child) => Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 7),
          child: RefreshIndicator(
            onRefresh: () async => model.callAllsurveys(context),
            child: apiData.isEmpty
                ? ListView(
                    children: [
                      SizedBox(
                        height: 400, // ensures scroll area
                        child: Center(
                          child: Text(
                            //"No surveys available",
                            "no_completed_surveys".tr(),
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,

                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: EdgeInsets.symmetric(vertical: 5.sp),

                    itemCount: apiData.length,
                    itemBuilder: (BuildContext context, int index) {
                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            SlideTransition2(
                              PreviewView(surveyinfo: apiData[index]),
                            ),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color.fromRGBO(241, 148, 138, 1),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          padding: EdgeInsets.all(15.sp),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 🔹 Top section (icon + name + note + date)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.bar_chart,
                                        color: Colors.white,
                                        size: 30.sp,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              apiData[index]['name'],
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                            Text(
                                              apiData[index]['note'] ?? 'n/a',
                                              style: const TextStyle(
                                                fontSize: 10,
                                                color: Colors.white,
                                              ),
                                            ),
                                            Text(
                                              apiData[index]['startdate'] !=
                                                      null
                                               ? 'date'.tr()+' : ${apiData[index]['startdate']}'
                                                  : 'date'.tr()+' n/a',
                                              style: const TextStyle(
                                                fontSize: 10,

                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Align(
                                        child: Icon(
                                          Icons.chevron_right,
                                          color: Colors.white,
                                          size: 30.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 1),
                                    child: Divider(
                                      color: Colors.white,
                                      thickness: 1,
                                    ),
                                  ),
                                ],
                              ),

                              // 🔹 Bottom section (remaining text/info)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'total_response_needed'.tr(),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        (apiData[index]['expected_responses'] ??
                                                'n/a')
                                            .toString(),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,

                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'completed_responses'.tr(),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        (apiData[index]['responses_count'] ??
                                                'n/a')
                                            .toString(),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'remaining_responses'.tr(),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        (apiData[index]['remaining_responses'] ??
                                                'n/a')
                                            .toString(),
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,

                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class PanelsSurveys extends StatelessWidget {
  final dynamic apiData;

  const PanelsSurveys({super.key, required this.apiData});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<SurveysViewModel>.reactive(
      viewModelBuilder: () => SurveysViewModel(),
      builder: (context, model, child) => Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 7),
          child: RefreshIndicator(
            onRefresh: () async => model.callAllsurveys(context),
            child: apiData.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(
                        height: 400, // ensures scroll area
                        child: Center(
                          child: Text(
                            //"No surveys available",
                            " ",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: EdgeInsets.symmetric(vertical: 5.sp),

                    itemCount: apiData.length,
                    itemBuilder: (BuildContext context, int index) {
                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            SlideTransition1(
                              PreviewView(surveyinfo: apiData[index]),
                            ),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 0, 100, 14),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          padding: EdgeInsets.all(15.sp),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 🔹 Top section (icon + name + note + date)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.bar_chart,
                                        color: Colors.white,
                                        size: 30.sp,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              apiData[index]['name'],
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                            Text(
                                              apiData[index]['note'] ?? 'n/a',
                                              style: const TextStyle(
                                                fontSize: 10,
                                                color: Colors.white,
                                              ),
                                            ),
                                            Text(
                                              apiData[index]['startdate'] !=
                                                      null
                                               ? 'date'.tr()+' : ${apiData[index]['startdate']}'
                                                  : 'date'.tr()+' n/a',
                                              style: const TextStyle(
                                                fontSize: 10,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Align(
                                        child: Icon(
                                          Icons.chevron_right,
                                          color: Colors.white,
                                          size: 30.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 1),
                                    child: Divider(
                                      color: Colors.white,
                                      thickness: 1,
                                    ),
                                  ),
                                ],
                              ),

                              // 🔹 Bottom section (remaining text/info)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                       Text(
                                        'total_response_needed'.tr(),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        (apiData[index]['expected_responses'] ??
                                                'n/a')
                                            .toString(),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                       Text(
                                        'completed_responses'.tr(),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        (apiData[index]['responses_count'] ??
                                                'n/a')
                                            .toString(),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,

                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'remaining_responses'.tr(),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        (apiData[index]['remaining_responses'] ??
                                                'n/a')
                                            .toString(),
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,

                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}
