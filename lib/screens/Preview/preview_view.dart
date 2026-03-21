// lib/screens/preview/preview_view.dart
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../appcore/utils/constants.dart';
import '../home/home_view.dart';
import 'preview_viewmodel.dart';

class PreviewView extends StatefulWidget {
  const PreviewView({Key? key, required this.surveyinfo}) : super(key: key);
  
  final dynamic surveyinfo;

  @override
  State<PreviewView> createState() => _PreviewViewState();
}

class _PreviewViewState extends State<PreviewView> {
  final PreviewViewModel _viewModel = PreviewViewModel();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Container(
          color: Colors.white,
          padding: EdgeInsets.all(15.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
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
                          builder: (_) => const HomeView(pageId: 1),
                        ),
                      );
                    },
                  ),
                  Text(
                    'take_survey'.tr(),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: AppGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              // Survey info listing
              Container(
                decoration: const BoxDecoration(
                  color: Color.fromARGB(255, 247, 241, 241),
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(17.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      _buildInfoRow('title'.tr(), widget.surveyinfo['name']),
                      const Divider(color: Color.fromARGB(68, 158, 158, 158)),
                      
                      _buildInfoRow(
                        'date_created'.tr(),
                        widget.surveyinfo['startdate'] ?? 'n/a',
                      ),
                      const Divider(color: Color.fromARGB(68, 158, 158, 158)),
                      
                      _buildInfoRow(
                        'points_per_response'.tr(),
                        widget.surveyinfo['points']?.toString() ?? 'n/a',
                      ),
                      const Divider(color: Color.fromARGB(68, 158, 158, 158)),
                      
                      _buildInfoRow(
                        'total_response_needed'.tr(),
                        widget.surveyinfo['expected_responses']?.toString() ?? 'n/a',
                      ),
                      const Divider(color: Color.fromARGB(68, 158, 158, 158)),
                      
                      _buildInfoRow(
                        'completed_responses'.tr(),
                        widget.surveyinfo['responses_count']?.toString() ?? 'n/a',
                      ),
                      const Divider(color: Color.fromARGB(68, 158, 158, 158)),
                      
                      _buildInfoRow(
                        'remaining_responses'.tr(),
                        widget.surveyinfo['remaining_responses']?.toString() ?? 'n/a',
                      ),
                      const Divider(color: Color.fromARGB(68, 158, 158, 158)),
                      
                      _buildInfoRow(
                        'survey_token'.tr(),
                        widget.surveyinfo['token'] ?? 'n/a',
                      ),
                    ],
                  ),
                ),
              ),

              // Proceed Button
              Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(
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
                      onPressed: () async {
                        await _viewModel.checkToken(
                          widget.surveyinfo['survey_id'],
                          widget.surveyinfo['token'],
                          context,
                        );
                      },
                      child: const Text('Proceed'),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    return Column(
      children: [
        Align(
          alignment: Alignment.topLeft,
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: AppGreen,
            ),
          ),
        ),
        Align(
          alignment: Alignment.topLeft,
          child: Text(
            value ?? 'n/a',
            style: const TextStyle(
              fontSize: 15,
              color: AppGreen,
            ),
          ),
        ),
      ],
    );
  }
}