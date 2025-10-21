class HolidayModel {
  final DateTime date;
  final String status;
  final String description;
  final String type; // Add this

  HolidayModel({
    required this.date,
    required this.status,
    this.description = '',
    this.type = '',
  });

  factory HolidayModel.fromJson(Map<String, dynamic> json) {
    String status;
    switch (json['type']) {
      case 'Public Holiday':
        status = 'Public';
        break;
      case 'Optional Holiday':
        status = 'Optional';
        break;
      case 'Company Holiday':
        status = 'Company';
        break;
      default:
        status = 'Public';
    }

    return HolidayModel(
      date: DateTime.parse(json['date']),
      status: status,
      description: json['description'] ?? '',
      type: json['type'] ?? '', // Add original type here
    );
  }
}
