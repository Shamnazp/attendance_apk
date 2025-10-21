class NotificationModel {
  final int id;
  final String title;
  final String message;
  final String type;
  final DateTime timestamp;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final String title = json['title'] ?? "General";
    String type;

    switch (title.toLowerCase()) {
      case "missed punch in":
      case "missed punch":
      case "Missed Punch In":
        type = "missed punch";
        break;
      case "late":
        type = "late";
        break;
      case "leave application":
      case "leave approved":
        type = "approval";
        break;
      case "leave rejected":
        type = "rejection";
        break;
      case "leave updated":
        type = "update"; // Add a new 'update' type
        break;
      case "employee removed":
        type = "removal";
        break;
      case "employee reactivated":
        type = "reactivation";
        break;
      default:
        type = "general";
    }

    return NotificationModel(
      id: json['id'],
      title: title,
      message: json['action'] ?? "",
      type: type,
      // Ensure correct parsing of the timestamp
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}
