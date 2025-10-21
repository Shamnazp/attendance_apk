import 'package:dio/dio.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Profile_screen/models/profile_model.dart';
import 'package:ziya_attendence_app/constants/api_endpoints.dart';

class ProfileService {
  final DioClient _dioClient;

  ProfileService({required DioClient dioClient}) : _dioClient = dioClient;

  Future<ProfileModel?> fetchProfile() async {
    try {
      final response = await _dioClient.dio.get(
        ApiEndpoints.userProfile,
        options: Options(headers: {"Content-Type": "application/json"}),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data["success"] == true && data["employee"] != null) {
          return ProfileModel.fromJson(data["employee"]);
        } else {
          throw Exception("Invalid response format: $data");
        }
      } else {
        throw Exception("Failed to fetch profile: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Profile fetch error: $e");
    }
  }
}
