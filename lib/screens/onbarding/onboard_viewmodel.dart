import 'package:flutter/material.dart';
import 'package:fortegatecollect/appcore/viewmodel/base_viewmodel.dart';

class OnboardingViewModel extends BaseViewModel {
  TextEditingController nameController = TextEditingController();
  bool obscure0 = true;

  void changeTempPasswordvisibility() {
    obscure0 = !obscure0;
    notifyListeners();
  }
}
