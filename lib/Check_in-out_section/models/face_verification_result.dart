class FaceVerificationResult {
  final bool success;
  final String? message;
  final String? timestamp;

  FaceVerificationResult({required this.success, this.message, this.timestamp});

  factory FaceVerificationResult.fromJson(Map<String, dynamic> json) {
    return FaceVerificationResult(
      success: json["success"] ?? false,
      message: json["message"],
      timestamp: json["timestamp"],
    );
  }
}
