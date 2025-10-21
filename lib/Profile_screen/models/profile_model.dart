import 'package:ziya_attendence_app/Constants/api_endpoints.dart';

class ProfileModel {
  final String name;
  final String employeeId;
  final String designation;
  final String department;
  final String profilePic;

  ProfileModel({
    required this.name,
    required this.employeeId,
    required this.designation,
    required this.department,
    required this.profilePic,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    // remove the "/api/" part for media paths
    final String serverUrl = ApiEndpoints.baseUrl.replaceFirst("/api/", "");

    return ProfileModel(
      profilePic:
          (json["profile_pic"] != null &&
                  json["profile_pic"].toString().isNotEmpty)
              ? "$serverUrl${json["profile_pic"]}"
              : "",
      name: "${json['first_name'] ?? ""} ${json['last_name'] ?? ""}".trim(),
      employeeId: json['employee_id'] ?? "",
      designation: json['designation'] ?? "",
      department: json['department'] ?? "",
    );
  }
}
