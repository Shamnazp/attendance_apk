import 'package:dio/dio.dart';
import 'package:ziya_attendence_app/Constants/api_endpoints.dart';

class QrVerificationService {
  final Dio _dio;

  QrVerificationService({required Dio dio}) : _dio = dio;

  Future<Response?> punchInWithQR({
    required String qrCode,
    required double latitude,
    required double longitude,
  }) async {
    try {
      return await _dio.post(
        ApiEndpoints.qrPunchIn,
        data: {
          "qr_code": qrCode,
          "phone_lat": latitude,
          "phone_lon": longitude,
        },
        options: Options(validateStatus: (status) => status! < 500),
      );
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    }
  }

  Future<Response?> punchOutWithQR({
    required String qrCode,
    required double latitude,
    required double longitude,
  }) async {
    try {
      return await _dio.post(
        ApiEndpoints.qrPunchOut,
        data: {
          "qr_code": qrCode,
          "phone_lat": latitude,
          "phone_lon": longitude,
        },
        options: Options(validateStatus: (status) => status! < 500),
      );
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    }
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      return e.response?.data["message"]?.toString() ??
          "Server error: ${e.response?.statusCode}";
    } else {
      return "Network error: ${e.message}";
    }
  }
}
