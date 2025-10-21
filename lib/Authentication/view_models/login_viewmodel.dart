import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Authentication/models/user_models.dart';
import 'package:ziya_attendence_app/Authentication/services/auth_service.dart';
import 'package:ziya_attendence_app/Constants/text_constants.dart';
import 'package:ziya_attendence_app/Api_service/token_utils/token_expiry_handler.dart';
import 'package:ziya_attendence_app/Api_service/token_utils/token_utils.dart';

class LoginViewModel extends ChangeNotifier {
  AuthService? _authService;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  bool _obscurePassword = true;
  bool get obscurePassword => _obscurePassword;
  bool _rememberMe = false;
  bool get rememberMe => _rememberMe;

  UserModel? _user;
  UserModel? get user => _user;
  String? _accessToken;
  String? _refreshToken;
  String? get token => _accessToken;
  String? get refreshToken => _refreshToken;

  // This is the property that was returning null. It depends on _user.
  String? get userId => _user?.id;
  String? get employeeId => _user?.employeeId;

  bool _isRefreshing = false;
  int _failedRefreshCount = 0;
  static const int _maxFailedRefreshAttempts = 3;

  LoginViewModel({DioClient? dioClient}) {
    if (dioClient != null) _authService = AuthService(dioClient: dioClient);
    _failedRefreshCount = 0;
  }

  void updateDioClient(DioClient dioClient) {
    _authService = AuthService(dioClient: dioClient);
  }

  void toggleLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void toggleRememberMe(bool value) {
    _rememberMe = value;
    notifyListeners();
  }

  // ✅ NEW: Function to reconstruct the basic UserModel from stored ID
  Future<void> _loadUserFromStorage() async {
    final storedUserId = await _secureStorage.read(key: "user_id");

    if (storedUserId != null && storedUserId.isNotEmpty) {
      try {
        // IMPORTANT: Adjust this to how your UserModel should be instantiated
        // with just an ID (e.g., using a fromJson or a dedicated constructor).
        // If your user model ID is an int, you must parse it.
        _user = UserModel.fromJson({
          // Assuming 'id' in UserModel is a String or accepts one
          "id": storedUserId,
          // You may need to add other minimal fields required by your app
        });
      } catch (e) {
        debugPrint("Failed to reconstruct UserModel from storage: $e");
      }
    }
  }

  Future<void> loadSavedCredentials() async {
    final savedEmail = await _secureStorage.read(key: "email");
    final savedPassword = await _secureStorage.read(key: "password");
    final savedAccess = await _secureStorage.read(key: "auth_token");
    final savedRefresh = await _secureStorage.read(key: "refresh");

    emailCtrl.text = savedEmail ?? "";
    passCtrl.text = savedPassword ?? "";
    _accessToken = savedAccess;
    _refreshToken = savedRefresh;
    _rememberMe = savedEmail != null && savedPassword != null;

    // ✅ FIX: Load the user data after loading tokens
    if (_accessToken != null) {
      await _loadUserFromStorage();
    }

    notifyListeners();
  }

  Future<String?> getValidAccessToken({
    bool showDialogOnExpired = true,
    bool forceSilent = false,
  }) async {
    if (_accessToken != null && !_accessToken!.isExpired) {
      _failedRefreshCount = 0;
      return _accessToken;
    }
    if (_refreshToken == null || _refreshToken!.isEmpty) {
      if (!forceSilent && showDialogOnExpired && _accessToken != null) {
        // ✅ FIX 1: Pass the LoginViewModel instance (this)
        TokenExpiryHandler.handleTokenExpired(this);
      }
      return null;
    }
    if (_isRefreshing) {
      await Future.doWhile(() async {
        await Future.delayed(const Duration(milliseconds: 150));
        return _isRefreshing;
      });
      return _accessToken;
    }
    _isRefreshing = true;
    try {
      final result = await _authService?.refreshAccessToken(_refreshToken!);
      if (result?["success"] == true && result?["access"] != null) {
        _accessToken = result?["access"];
        _failedRefreshCount = 0;
        await _secureStorage.write(key: "auth_token", value: _accessToken);
        notifyListeners();
        return _accessToken;
      } else {
        _failedRefreshCount++;
        if (_failedRefreshCount >= _maxFailedRefreshAttempts &&
            showDialogOnExpired &&
            !forceSilent &&
            _accessToken != null) {
          // ✅ FIX 2: Pass the LoginViewModel instance (this)
          TokenExpiryHandler.handleTokenExpired(this);
          _failedRefreshCount = 0;
        }
        return null;
      }
    } catch (_) {
      _failedRefreshCount++;
      if (_failedRefreshCount >= _maxFailedRefreshAttempts &&
          showDialogOnExpired &&
          !forceSilent &&
          _accessToken != null) {
        // ✅ FIX 3: Pass the LoginViewModel instance (this)
        TokenExpiryHandler.handleTokenExpired(this);
        _failedRefreshCount = 0;
      }
      return null;
    } finally {
      _isRefreshing = false;
    }
  }

  // Login method (where user is saved)
  Future<Map<String, dynamic>> login() async {
    final email = emailCtrl.text.trim();
    final password = passCtrl.text.trim();

    _setLoading(true);
    try {
      final result = await _authService?.login(email, password);

      if (result?[TextConstants.success] == true) {
        _user = result?["user"] as UserModel?;
        _accessToken = result?["access"];
        _refreshToken = result?["refresh"];
        _failedRefreshCount = 0;

        if (_accessToken != null && _user?.id != null) {
          await _secureStorage.write(key: "auth_token", value: _accessToken);
          await _secureStorage.write(
            key: "refresh",
            value: _refreshToken ?? "",
          );
          // ✅ Ensure user_id is saved after successful login
          await _secureStorage.write(
            key: "user_id",
            value: _user!.id.toString(),
          );
        }

        if (_rememberMe) {
          await _secureStorage.write(key: "email", value: email);
          await _secureStorage.write(key: "password", value: password);
        } else {
          await _secureStorage.delete(key: "email");
          await _secureStorage.delete(key: "password");
        }

        notifyListeners();
      }

      return result ??
          {
            TextConstants.success: false,
            TextConstants.message: "Unexpected error",
          };
    } catch (e) {
      return {
        TextConstants.success: false,
        TextConstants.message: e.toString(),
      };
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    try {
      final refresh = await _secureStorage.read(key: "refresh") ?? "";
      if (refresh.isNotEmpty) await _authService?.logout(refresh);

      _user = null;
      _accessToken = null;
      _refreshToken = null;
      _failedRefreshCount = 0;

      await _secureStorage.deleteAll();
      notifyListeners();
    } catch (_) {}
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void resetFailedRefreshCount() => _failedRefreshCount = 0;

  @override
  void dispose() {
    emailCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }
}
