import 'package:dio/dio.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Constants/api_endpoints.dart';

class AttendanceService {
  final DioClient dioClient;

  AttendanceService({required this.dioClient});

  Future<Map<String, dynamic>> fetchAttendanceReport() async {
    try {
      final response = await dioClient.dio.get(ApiEndpoints.attendanceReport);
      return response.data as Map<String, dynamic>;
    } on DioError catch (e) {
      throw Exception(
        'Failed to load attendance report: ${e.response?.statusCode ?? e.message}',
      );
    }
  }
}
