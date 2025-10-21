import 'package:dio/dio.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Authentication/view_models/login_viewmodel.dart';
import 'package:ziya_attendence_app/Constants/api_endpoints.dart';
import 'package:ziya_attendence_app/Check_in-out_section/models/punch_in_out_model.dart';
import 'package:ziya_attendence_app/Api_service/token_utils/token_expiry_handler.dart';

class PunchInOutService {
  final Dio _dio;
  final LoginViewModel loginVM;

  PunchInOutService({required this.loginVM})
    : _dio = DioClient(loginVM: loginVM).dio;

  Future<List<AttendanceRecord>> fetchAttendance() async {
    final token = await loginVM.getValidAccessToken();
    if (token == null || token.isEmpty) {
      // ✅ FIX 1: Pass loginVM here
      TokenExpiryHandler.handleTokenExpired(loginVM);
      return [];
    }

    try {
      final response = await _dio.get(
        ApiEndpoints.employeeAttendance,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      if (response.statusCode == 200 && response.data["success"] == true) {
        final attendanceByDate =
            response.data["attendance_by_date"] as List<dynamic>? ?? [];
        final List<AttendanceRecord> records = [];

        for (var dateEntry in attendanceByDate) {
          final date = dateEntry["date"] as String;
          final sessions = dateEntry["sessions"] as List<dynamic>? ?? [];
          for (var session in sessions) {
            records.add(AttendanceRecord.fromSessionJson(session, date));
          }
        }
        return records;
      } else {
        throw Exception(response.data["message"] ?? "Fetch failed");
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        // ✅ FIX 2: Pass loginVM here
        TokenExpiryHandler.handleTokenExpired(loginVM);
      }
      throw Exception(e.message ?? "Fetch failed");
    }
  }

  Future<Map<String, dynamic>> punchIn(Map<String, dynamic> payload) async {
    return _sendPunch("punch-in/", payload);
  }

  Future<Map<String, dynamic>> punchOut(Map<String, dynamic> payload) async {
    return _sendPunch("punch-out/", payload);
  }

  Future<Map<String, dynamic>> _sendPunch(
    String path,
    Map<String, dynamic> payload,
  ) async {
    final token = await loginVM.getValidAccessToken();
    if (token == null || token.isEmpty) {
      // ✅ FIX 3: Pass loginVM here
      TokenExpiryHandler.handleTokenExpired(loginVM);
      return {};
    }

    try {
      final response = await _dio.post(
        path,
        data: payload,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );
      return response.data ?? {};
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        // 🛑 ORIGINAL LINE: TokenExpiryHandler.handleTokenExpired(context: );
        // ✅ FIX 4: Pass loginVM here (context is optional for handler, so it can use the GlobalKey)
        TokenExpiryHandler.handleTokenExpired(loginVM);
      }
      throw Exception(e.message ?? "Punch failed");
    }
  }
}
