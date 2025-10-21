import 'package:flutter/foundation.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Profile_screen/models/profile_model.dart';
import 'package:ziya_attendence_app/Profile_screen/services/ProfileService.dart';

class ProfileViewModel extends ChangeNotifier {
  final ProfileService _service;

  ProfileViewModel({required DioClient dioClient})
    : _service = ProfileService(dioClient: dioClient);

  ProfileModel? _profile;
  ProfileModel? get profile => _profile;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  /// Load profile (optionally force refresh)
  Future<void> loadProfile({bool forceRefresh = false}) async {
    if (_profile != null && !forceRefresh) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _profile = await _service.fetchProfile();
    } catch (e) {
      _error = e.toString();
      _profile = null; // clear old profile
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Manual refresh
  Future<void> refreshProfile() async {
    await loadProfile(forceRefresh: true);
  }

  /// Clear cached profile
  void clearProfile() {
    _profile = null;
    notifyListeners();
  }
}
