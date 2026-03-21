// lib/appcore/viewmodel/base_viewmodel.dart
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class BaseViewModel extends ChangeNotifier {
  bool _busy = false;
  String? _errorMessage;

  bool get busy => _busy;
  String? get errorMessage => _errorMessage;

  /// Set busy state
  void setBusy(bool value) {
    _busy = value;
    notifyListeners();
  }

  /// Set error message
  void setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Show loading indicator
  Future<void> showLoading({String? message}) async {
    await EasyLoading.show(
      status: message ?? 'Please wait...',
      maskType: EasyLoadingMaskType.clear,
    );
  }

  /// Dismiss loading indicator
  Future<void> dismissLoading() async {
    await EasyLoading.dismiss();
  }

  /// Run a task with loading indicator
  Future<T?> runBusyFuture<T>(
    Future<T> Function() task, {
    String? loadingMessage,
    bool showLoading = false,
  }) async {
    try {
      setBusy(true);
      if (showLoading) await this.showLoading(message: loadingMessage);
      
      final result = await task();
      
      setBusy(false);
      if (showLoading) await dismissLoading();
      
      return result;
    } catch (e) {
      setBusy(false);
      if (showLoading) await dismissLoading();
      
      setError(e.toString());
      rethrow;
    }
  }

  @override
  void dispose() {
    EasyLoading.dismiss();
    super.dispose();
  }
}