class LeaveRequestModel {
  final bool success;
  final String message;
  final Map<String, dynamic>? data;

  LeaveRequestModel({required this.success, required this.message, this.data});

  factory LeaveRequestModel.fromJson(Map<String, dynamic> json) {
    return LeaveRequestModel(
      success: json["success"] ?? false,
      message: json["message"] ?? "",
      data: json["data"],
    );
  }
}
