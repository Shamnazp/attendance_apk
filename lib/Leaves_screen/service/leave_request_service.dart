import 'dart:io';
import 'package:dio/dio.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Constants/api_endpoints.dart';
import 'package:ziya_attendence_app/Leaves_screen/models/leave_request_model.dart';

class LeaveRequestService {
  final DioClient dioClient;

  LeaveRequestService({required this.dioClient});

  Future<LeaveRequestModel> applyLeave({
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
    File? attachment,
  }) async {
    try {
      // Prepare form data
      FormData formData = FormData.fromMap({
        "leave_type": leaveType,
        "start_date": startDate,
        "end_date": endDate,
        "reason": reason,
        if (attachment != null)
          "attachments": await MultipartFile.fromFile(attachment.path),
      });

      // POST request using DioClient
      final response = await dioClient.dio.post(
        ApiEndpoints.applyLeave,
        data: formData,
      );

      // Success: parse response
      if (response.statusCode == 200 || response.statusCode == 201) {
        return LeaveRequestModel.fromJson(response.data);
      } else {
        throw Exception("Failed to apply leave: ${response.data}");
      }
    } on DioError catch (e) {
      // Dio specific error handling
      final errorMsg = e.response?.data.toString() ?? e.message;
      throw Exception("Leave apply error: $errorMsg");
    } catch (e) {
      throw Exception("Leave apply error: $e");
    }
  }
}
