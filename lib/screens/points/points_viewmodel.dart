// lib/screens/points/points_viewmodel.dart
import 'package:flutter/material.dart';
import 'package:fortegatecollect/appcore/providers.dart/app_provider.dart';
import 'package:provider/provider.dart';
import '../../appcore/helpers/snackbar_helper.dart';
import '../../appcore/viewmodel/base_viewmodel.dart';

class PointsViewModel extends BaseViewModel {
  Future<void> loadPoints(BuildContext context) async {
    final appProvider = context.read<AppProvider>();
    await appProvider.fetchPoints(context);
  }

  Future<void> createPointRequest({
    required BuildContext context,
    required Map<String, dynamic> data,
  }) async {
    try {
      await showLoading(message: 'Submitting request...');

      final appProvider = context.read<AppProvider>();
      await appProvider.createPointRequest(context: context, data: data);

      await dismissLoading();

      // Small delay before showing snackbar
      await Future.delayed(const Duration(milliseconds: 100));

      if (context.mounted) {
        SnackbarHelper.showSuccess(context, 'Request submitted successfully');
      }
    } catch (e) {
      await dismissLoading();
      debugPrint('❌ Create point request error: $e');
      
      // Small delay before showing snackbar
      await Future.delayed(const Duration(milliseconds: 100));
      
      if (context.mounted) {
        SnackbarHelper.showError(context, 'Failed to submit request');
      }
    }
  }
}