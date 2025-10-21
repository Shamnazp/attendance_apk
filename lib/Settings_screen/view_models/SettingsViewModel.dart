import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Authentication/services/auth_service.dart';
import 'package:ziya_attendence_app/Authentication/views/login_screen.dart';
import 'package:ziya_attendence_app/Profile_screen/view_models/ProfileViewModel.dart';

class SettingsViewModel extends ChangeNotifier {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  bool _isLoading = false;
  String? _email;

  bool get isLoading => _isLoading;
  String? get email => _email;

  SettingsViewModel() {
    loadEmail();
  }

  /// Load email from secure storage
  Future<void> loadEmail() async {
    _isLoading = true;
    notifyListeners();

    final storedEmail = await _storage.read(key: "email");
    _email = storedEmail ?? "-";

    _isLoading = false;
    notifyListeners();
  }

  /// Update email and save to secure storage
  Future<void> updateEmail(String newEmail) async {
    _isLoading = true;
    notifyListeners();

    _email = newEmail;
    await _storage.write(key: "email", value: newEmail);

    _isLoading = false;
    notifyListeners();
  }

  /// Logout function
  Future<void> logout(BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      final refreshToken = await _storage.read(key: "refresh") ?? "";
      final authService = Provider.of<AuthService>(context, listen: false);

      if (refreshToken.isNotEmpty) {
        await authService.logout(refreshToken);
      }

      // Clear local storage
      await _storage.deleteAll();

      // Clear cached profile
      final profileVM = Provider.of<ProfileViewModel>(context, listen: false);
      profileVM.clearProfile();

      // Navigate to login
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Logout failed: ${e.toString()}')));
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
