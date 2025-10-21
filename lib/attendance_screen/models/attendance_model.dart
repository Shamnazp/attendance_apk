class AttendanceDay {
  final String date;
  final String status;
  final String? firstPunchIn;
  final String? lastPunchOut;
  final String? attendanceType;
  final String? location;

  AttendanceDay({
    required this.date,
    required this.status,
    this.firstPunchIn,
    this.lastPunchOut,
    this.attendanceType,
    this.location,
  });

  factory AttendanceDay.fromJson(Map<String, dynamic> json) {
    return AttendanceDay(
      date: json['date'] ?? '',
      status: json['status'] ?? 'absent',
      firstPunchIn: json['first_punch_in'],
      lastPunchOut: json['last_punch_out'],
      attendanceType: json['attendance_type'],
      location: json['location'],
    );
  }
}
