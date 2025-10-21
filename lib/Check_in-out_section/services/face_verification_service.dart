import 'dart:io';
import 'package:dio/dio.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Check_in-out_section/models/face_verification_result.dart';
import 'package:ziya_attendence_app/Constants/api_endpoints.dart';

class FaceVerificationService {
  final DioClient _dioClient;

  FaceVerificationService({required DioClient dioClient})
    : _dioClient = dioClient;

  Future<FaceVerificationResult> _verifyFaceRequest({
    required File imageFile,
    required String userId,
    required double latitude,
    required double longitude,
    required String endpoint,
  }) async {
    try {
      endpoint = endpoint.trim().replaceFirst(RegExp(r'^/'), '');

      final formData = FormData.fromMap({
        "user_id": userId,
        "latitude": latitude.toString(),
        "longitude": longitude.toString(),
        "image": await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.path.split('/').last,
        ),
      });

      final response = await _dioClient.dio.post(
        endpoint,
        data: formData,
        options: Options(headers: {"Content-Type": "multipart/form-data"}),
      );

      if (response.statusCode == 200) {
        return FaceVerificationResult.fromJson(response.data);
      } else {
        return FaceVerificationResult(
          success: false,
          message: "Server error: ${response.statusCode}",
        );
      }
    } on DioException catch (e) {
      return FaceVerificationResult(
        success: false,
        message:
            e.response?.data['detail'] ??
            e.response?.data['error'] ??
            e.response?.data['message'] ??
            e.message ??
            "Something went wrong",
      );
    } catch (e) {
      return FaceVerificationResult(success: false, message: e.toString());
    }
  }

  // PUNCH-IN / CHECK-IN method (calls faceVerify)
  Future<FaceVerificationResult> punchInWithFace({
    required File imageFile,
    required String userId,
    required double latitude,
    required double longitude,
  }) => _verifyFaceRequest(
    imageFile: imageFile,
    userId: userId,
    latitude: latitude,
    longitude: longitude,
    endpoint: ApiEndpoints.faceVerify, // Calls the Django FaceVerifyView
  );

  // PUNCH-OUT / CHECK-OUT method (calls faceLogout)
  Future<FaceVerificationResult> punchOutWithFace({
    required File imageFile,
    required String userId,
    required double latitude,
    required double longitude,
  }) => _verifyFaceRequest(
    imageFile: imageFile,
    userId: userId,
    latitude: latitude,
    longitude: longitude,
    endpoint:
        ApiEndpoints.faceLogout, // Calls the assumed Django FaceLogoutView
  );
}
