class OverviewModel {
  final int presence;
  final int absence;
  final int leaves;

  OverviewModel({
    required this.presence,
    required this.absence,
    required this.leaves,
  });

  factory OverviewModel.fromJson(Map<String, dynamic> json) {
    return OverviewModel(
      presence: json["presence_count"] ?? 0,
      absence: json["absence_count"] ?? 0,
      leaves: json["leave_count"] ?? 0,
    );
  }
}
