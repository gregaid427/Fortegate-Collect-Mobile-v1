// lib/screens/surveys/surveys_viewmodel.dart
import 'package:flutter/material.dart';
import 'package:fortegatecollect/appcore/providers.dart/app_provider.dart';
import 'package:provider/provider.dart';
import '../../appcore/viewmodel/base_viewmodel.dart';

class SurveysViewModel extends BaseViewModel {
  Future<void> callAllsurveys(BuildContext context) async {
    final appProvider = context.read<AppProvider>();
    if (appProvider.userId != null) {
      await appProvider.fetchSurveys();
    }
  }
}