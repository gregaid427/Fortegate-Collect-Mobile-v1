// lib/screens/settings/settings_viewmodel.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fortegatecollect/appcore/providers.dart/app_provider.dart' show AppProvider;
import 'package:provider/provider.dart';
import '../../appcore/helpers/storage_helper.dart';
import '../../appcore/helpers/snackbar_helper.dart';
import '../../appcore/viewmodel/base_viewmodel.dart';

class SettingsViewModel extends BaseViewModel {
  String _name = "";
  String _phone = "";
  String _email = "";
  String _language = "English";

  // Getters
  String get name => _name;
  String get phone => _phone;
  String get email => _email;
  String get language => _language;

  // Setters
  set name(String value) {
    _name = value;
    notifyListeners();
  }

  set phone(String value) {
    _phone = value;
    notifyListeners();
  }

  set email(String value) {
    _email = value;
    notifyListeners();
  }

  set language(String value) {
    _language = value;
    notifyListeners();
  }

  void loadUserData(BuildContext context) {
    final appProvider = context.read<AppProvider>();
    _name = appProvider.name ?? '';
    _phone = appProvider.phone ?? '';
    _email = appProvider.email ?? '';
    
    // Load language from storage
    _loadLanguage();
    
    notifyListeners();
  }

  Future<void> _loadLanguage() async {
    final storedLanguage = await StorageHelper.getLanguage();
    _language = storedLanguage ?? 'English';
    notifyListeners();
  }

  Future<void> setProfileImage(File? file, BuildContext context) async {
    if (file != null) {
      // Store image path
      await StorageHelper.setLanguage(file.path); // Or create separate method
      
      // Update provider
      final appProvider = context.read<AppProvider>();
      appProvider.setProfileImagePath(file.path);
      
      if (context.mounted) {
        SnackbarHelper.showSuccess(context, 'Profile image updated');
      }
      
      notifyListeners();
    }
  }

  Future<void> callUpdateProfile(BuildContext context) async {
    final appProvider = context.read<AppProvider>();
    
    await appProvider.updateProfile(
      context: context,
      name: _name,
      email: _email,
      phone: _phone,
    );
  }
}