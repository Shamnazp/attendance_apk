import 'package:dio/dio.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Constants/api_endpoints.dart';
import 'package:ziya_attendence_app/Constants/text_constants.dart';
import 'package:ziya_attendence_app/Authentication/models/user_models.dart';
import 'package:ziya_attendence_app/Authentication/models/otp_Response_model.dart';
import 'package:ziya_attendence_app/Authentication/models/reset_response_model.dart';

class AuthService {
  final DioClient dioClient;

  AuthService({required this.dioClient});

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await dioClient.dio.post(
        ApiEndpoints.login,
        data: {"email": email, "password": password},
      );

      final data = response.data;
      if (response.statusCode == 200 && data["success"] == true) {
        final user = UserModel.fromJson(data["user"] ?? {});
        final access = data["access"] ?? "";
        final refresh = data["refresh"] ?? "";
        return {
          "success": true,
          "user": user,
          "access": access,
          "refresh": refresh,
        };
      } else {
        return {
          "success": false,
          "message": data["message"] ?? TextConstants.loginFailed,
        };
      }
    } on DioError catch (e) {
      return {
        "success": false,
        "message": e.response?.data['message'] ?? "Error: ${e.message}",
      };
    } catch (e) {
      return {"success": false, "message": "Error: $e"};
    }
  }

  /// Logout user by calling backend and blacklisting refresh token
  Future<Map<String, dynamic>> logout(String refreshToken) async {
    try {
      final response = await dioClient.dio.post(
        ApiEndpoints.logout, // your Django logout endpoint
        data: {"refresh": refreshToken},
      );

      final data = response.data;
      if (response.statusCode == 205 && data["success"] == true) {
        return {
          "success": true,
          "message": data["message"] ?? "Logout successful",
        };
      } else {
        return {
          "success": false,
          "message": data["message"] ?? "Logout failed",
        };
      }
    } on DioError catch (e) {
      return {
        "success": false,
        "message": e.response?.data['message'] ?? "Error: ${e.message}",
      };
    } catch (e) {
      return {"success": false, "message": "Error: $e"};
    }
  }

  Future<Map<String, dynamic>> refreshAccessToken(String refreshToken) async {
    try {
      final response = await dioClient.dio.post(
        ApiEndpoints.refreshToken,
        data: {"refresh": refreshToken},
        options: Options(headers: {"Authorization": ""}),
      );

      final data = response.data;
      if (response.statusCode == 200 && data["success"] == true) {
        return {"success": true, "access": data["access"] ?? ""};
      } else {
        return {
          "success": false,
          "message": data["message"] ?? "Refresh failed",
        };
      }
    } on DioError catch (e) {
      return {
        "success": false,
        "message": e.response?.data['message'] ?? "Error: ${e.message}",
      };
    } catch (e) {
      return {"success": false, "message": "Error: $e"};
    }
  }

  // Forgot Password
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await dioClient.dio.post(
        ApiEndpoints.forgotPassword,
        data: {"email": email},
        options: Options(headers: {"Authorization": ""}),
      );

      final data = response.data;

      if (response.statusCode == 200) {
        return {"success": true, "message": data["message"] ?? "OTP sent"};
      } else {
        return {"success": false, "message": data["error"] ?? "Error"};
      }
    } on DioError catch (e) {
      return {
        "success": false,
        "message": e.response?.data['message'] ?? "Error: ${e.message}",
      };
    }
  }

  // Verify OTP
  Future<OtpResponseModel> verifyOtp(String email, String otp) async {
    try {
      final response = await dioClient.dio.post(
        ApiEndpoints.verifyOtp,
        data: {"email": email, "otp": otp},
        options: Options(headers: {"Authorization": ""}),
      );

      return OtpResponseModel.fromJson(response.data);
    } on DioError catch (e) {
      return OtpResponseModel(success: false, error: e.message);
    } catch (e) {
      return OtpResponseModel(success: false, error: "Error: $e");
    }
  }

  // Resend OTP
  Future<OtpResponseModel> resendOtp(String email) async {
    try {
      final response = await dioClient.dio.post(
        ApiEndpoints.resendOtp,
        data: {"email": email},
        options: Options(headers: {"Authorization": ""}),
      );

      return OtpResponseModel.fromJson(response.data);
    } on DioError catch (e) {
      return OtpResponseModel(success: false, error: e.message);
    } catch (e) {
      return OtpResponseModel(success: false, error: "Error: $e");
    }
  }

  // Reset Password
  Future<ResetResponseModel> resetPassword(
    String email,
    String newPassword,
  ) async {
    try {
      final response = await dioClient.dio.post(
        ApiEndpoints.resetPassword,
        data: {"email": email, "new_password": newPassword},
        options: Options(headers: {"Authorization": ""}),
      );

      return ResetResponseModel.fromJson(response.data);
    } on DioError catch (e) {
      return ResetResponseModel(success: false, error: e.message);
    } catch (e) {
      return ResetResponseModel(success: false, error: "Error: $e");
    }
  }
}
