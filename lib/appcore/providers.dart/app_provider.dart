// lib/appcore/providers/app_provider.dart
import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../helpers/storage_helper.dart';
import '../helpers/snackbar_helper.dart';
import '../viewmodel/base_viewmodel.dart';

class AppProvider extends BaseViewModel {
  // ═══════════════════════════════════════════════════════════
  // USER DATA
  // ═══════════════════════════════════════════════════════════
  
  String? _userId;
  String? _name;
  String? _email;
  String? _phone;
  String? _fcmToken;
  int? _points;
  String? _profileImagePath;
  String? _country;
  String? _language;

  // ═══════════════════════════════════════════════════════════
  // SURVEYS
  // ═══════════════════════════════════════════════════════════
  
  List<dynamic> _allSurveys = [];
  List<dynamic> _newSurveys = [];
  List<dynamic> _ongoingSurveys = [];
  List<dynamic> _completedSurveys = [];

  // ═══════════════════════════════════════════════════════════
  // STATS
  // ═══════════════════════════════════════════════════════════
  
  int _totalSurveys = 0;
  int _ongoingCount = 0;
  int _newCount = 0;

  // ═══════════════════════════════════════════════════════════
  // GETTERS
  // ═══════════════════════════════════════════════════════════
  
  String? get userId => _userId;
  String? get name => _name;
  String? get email => _email;
  String? get phone => _phone;
  String? get fcmToken => _fcmToken;
  int? get points => _points;
  String? get profileImagePath => _profileImagePath;
  String? get country => _country;
  String? get language => _language;
  
  List<dynamic> get allSurveys => _allSurveys;
  List<dynamic> get newSurveys => _newSurveys;
  List<dynamic> get ongoingSurveys => _ongoingSurveys;
  List<dynamic> get completedSurveys => _completedSurveys;
  
  int get totalSurveys => _totalSurveys;
  int get ongoingCount => _ongoingCount;
  int get newCount => _newCount;

  // ═══════════════════════════════════════════════════════════
  // SETTERS
  // ═══════════════════════════════════════════════════════════

  void setProfileImagePath(String? path) {
    _profileImagePath = path;
    notifyListeners();
  }

  void setCountry(String? country) {
    _country = country;
    notifyListeners();
  }

  void setLanguage(String? language) {
    _language = language;
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════════════
  // LOAD USER FROM STORAGE
  // ═══════════════════════════════════════════════════════════

  Future<void> loadUser() async {
    try {
      final user = await StorageHelper.getUser();
      if (user == null) {
        debugPrint('⚠️ No user in storage');
        return;
      }

      _userId = user['_id'] ?? user['id'];
      _name = user['name'];
      _email = user['email'];
      _phone = user['phone'];
      _fcmToken = user['fcm_token'];
      _points = user['points'] ?? 0;
      _country = user['country'] ?? 'Ghana';

      // Load language from storage
      _language = await StorageHelper.getLanguage() ?? 'English';

      // Load profile image path if exists
      // You can store this separately or add to user data
      _profileImagePath = user['profileImagePath'];

      notifyListeners();
      debugPrint('✅ User loaded from storage');
      debugPrint('   - ID: $_userId');
      debugPrint('   - Name: $_name');
      debugPrint('   - Email: $_email');
      debugPrint('   - Points: $_points');
    } catch (e) {
      debugPrint('❌ Error loading user: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // UPDATE USER DATA
  // ═══════════════════════════════════════════════════════════

  Future<void> updateProfile({
    required BuildContext context,
    required String name,
    required String email,
    required String phone,
  }) async {
    if (_userId == null) return;

    try {
      await showLoading(message: 'Updating profile...');

      final result = await ApiService.instance.respondent.updateProfile(
        userId: _userId!,
        name: name,
        email: email,
        phone: phone,
      );

      await dismissLoading();

      if (result['success'] == 1) {
        _name = name;
        _email = email;
        _phone = phone;
        notifyListeners();

        // Update storage
        final user = await StorageHelper.getUser();
        if (user != null) {
          user['name'] = name;
          user['email'] = email;
          user['phone'] = phone;
          await StorageHelper.setUser(user);
        }

        if (context.mounted) {
          SnackbarHelper.showSuccess(context, 'Profile updated successfully');
        }
      } else {
        if (context.mounted) {
          SnackbarHelper.showError(
            context,
            result['message'] ?? 'Update failed',
          );
        }
      }
    } catch (e) {
      await dismissLoading();
      debugPrint('❌ Update profile error: $e');
      if (context.mounted) {
        SnackbarHelper.showError(context, 'Failed to update profile');
      }
    }
  }

  // ═══════════════════════════════════════════════════════════
  // FETCH SURVEYS
  // ═══════════════════════════════════════════════════════════

  Future<void> fetchSurveys() async {
    if (_userId == null) {
      debugPrint('⚠️ Cannot fetch surveys - no user ID');
      return;
    }

    try {
      debugPrint('📡 Fetching surveys for user: $_userId');

      final result = await ApiService.instance.respondent.allSurveys(_userId!);

      if (result['data'] == null) {
        _allSurveys = [];
        _newSurveys = [];
        _ongoingSurveys = [];
        _completedSurveys = [];
      } else {
        final surveys = List<dynamic>.from(result['data']);

        // Filter active surveys
        _allSurveys = surveys.where((s) => s['active'] != 'N').toList();

        // Filter new surveys (no token)
        _newSurveys = surveys
            .where((s) => s['token'] == null && s['active'] != 'N')
            .toList();

        // Filter completed surveys
        _completedSurveys = surveys
            .where((s) =>
                s['responses_count'] != null &&
                s['responses_count'] > 0 &&
                s['remaining_responses'] == 0)
            .toList();

        // Filter ongoing surveys
        _ongoingSurveys = surveys
            .where((s) => s['completed'] == 'N' && s['active'] != 'N')
            .toList();

        _totalSurveys = _allSurveys.length;
        _ongoingCount = _ongoingSurveys.length;
        _newCount = _newSurveys.length;
      }

      notifyListeners();
      debugPrint('✅ Surveys fetched:');
      debugPrint('   - Total: $_totalSurveys');
      debugPrint('   - New: $_newCount');
      debugPrint('   - Ongoing: $_ongoingCount');
      debugPrint('   - Completed: ${_completedSurveys.length}');
    } catch (e) {
      debugPrint('❌ Fetch surveys error: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // FETCH POINTS
  // ═══════════════════════════════════════════════════════════

  Future<void> fetchPoints(BuildContext context) async {
    if (_userId == null) {
      debugPrint('⚠️ Cannot fetch points - no user ID');
      return;
    }

    try {
      debugPrint('📡 Fetching points for user: $_userId');

      final result = await ApiService.instance.respondent.syncPoints(_userId!);

      if (result['success'] == 1) {
        _points = result['data']['currentPoints'] ?? 0;
        notifyListeners();

        // Update storage
        final user = await StorageHelper.getUser();
        if (user != null) {
          user['points'] = _points;
          await StorageHelper.setUser(user);
        }

        debugPrint('✅ Points updated: $_points');
      } else {
        debugPrint('⚠️ Failed to fetch points: ${result['message']}');
      }
    } catch (e) {
      debugPrint('❌ Fetch points error: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // CREATE POINT REQUEST
  // ═══════════════════════════════════════════════════════════

  Future<void> createPointRequest({
    required BuildContext context,
    required Map<String, dynamic> data,
  }) async {
    try {
      await showLoading(message: 'Submitting request...');

      final result = await ApiService.instance.point.createRequest(data);

      await dismissLoading();

      if (result['success'] == 1) {
        if (context.mounted) {
          SnackbarHelper.showSuccess(context, 'Request submitted successfully');
        }
      } else {
        if (context.mounted) {
          SnackbarHelper.showError(
            context,
            result['message'] ?? 'Request failed',
          );
        }
      }
    } catch (e) {
      await dismissLoading();
      debugPrint('❌ Create point request error: $e');
      if (context.mounted) {
        SnackbarHelper.showError(context, 'Failed to submit request');
      }
    }
  }

  // ═══════════════════════════════════════════════════════════
  // GET STATS (for Landing View)
  // ═══════════════════════════════════════════════════════════

  Future<void> fetchStats() async {
    if (_userId == null) {
      debugPrint('⚠️ Cannot fetch stats - no user ID');
      return;
    }

    try {
      debugPrint('📡 Fetching stats for user: $_userId');

      final result = await ApiService.instance.respondent.getStats(_userId!);

      if (result['success'] == 1 && result['data'] != null) {
        // Update stats from API if needed
        debugPrint('✅ Stats fetched successfully');
      }
    } catch (e) {
      debugPrint('❌ Fetch stats error: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // CLEAR ALL DATA (LOGOUT)
  // ═══════════════════════════════════════════════════════════

  Future<void> logout() async {
    _userId = null;
    _name = null;
    _email = null;
    _phone = null;
    _fcmToken = null;
    _points = null;
    _profileImagePath = null;
    _country = null;
    _language = null;
    _allSurveys = [];
    _newSurveys = [];
    _ongoingSurveys = [];
    _completedSurveys = [];
    _totalSurveys = 0;
    _ongoingCount = 0;
    _newCount = 0;

    await StorageHelper.clearAll();
    notifyListeners();
    debugPrint('✅ User logged out');
  }
}