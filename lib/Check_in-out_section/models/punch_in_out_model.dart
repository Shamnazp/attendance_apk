class AttendanceRecord {
  final int id;
  final int employee;
  final String date;
  final DateTime? inTime;
  final DateTime? outTime;
  final String? attendanceType;
  final String? location;
  final bool punchIn;
  final String? status;
  final double? latitude;
  final double? longitude;

  AttendanceRecord({
    required this.id,
    required this.employee,
    required this.date,
    this.inTime,
    this.outTime,
    this.attendanceType,
    this.location,
    required this.punchIn,
    this.status,
    this.latitude,
    this.longitude,
  });

  AttendanceRecord copyWith({
    int? id,
    int? employee,
    String? date,
    DateTime? inTime,
    DateTime? outTime,
    String? attendanceType,
    String? location,
    bool? punchIn,
    String? status,
    double? latitude,
    double? longitude,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      employee: employee ?? this.employee,
      date: date ?? this.date,
      inTime: inTime ?? this.inTime,
      outTime: outTime ?? this.outTime,
      attendanceType: attendanceType ?? this.attendanceType,
      location: location ?? this.location,
      punchIn: punchIn ?? this.punchIn,
      status: status ?? this.status,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  factory AttendanceRecord.fromSessionJson(
    Map<String, dynamic> json,
    String date,
  ) {
    final String? inTimeStr = json['in_time'];
    final String? outTimeStr = json['out_time'];
    final String? locationStr = json['location'];

    DateTime? parseTime(String? timeStr) {
      if (timeStr == null) return null;
      try {
        return DateTime.parse("$date $timeStr".replaceAll(' ', 'T'));
      } catch (_) {
        return null;
      }
    }

    double? latitude;
    double? longitude;

    if (locationStr != null && locationStr.contains(',')) {
      final parts = locationStr.split(',').map((e) => e.trim()).toList();
      latitude = double.tryParse(parts[0]);
      longitude = double.tryParse(parts[1]);
    }

    return AttendanceRecord(
      id: json['session_id'] ?? 0,
      employee: 0,
      date: date,
      inTime: parseTime(inTimeStr),
      outTime: parseTime(outTimeStr),
      attendanceType: json['attendance_type'],
      location: locationStr,
      punchIn: json['punch_in'] ?? false,
      status: json['status'],
      latitude: latitude,
      longitude: longitude,
    );
  }
}
