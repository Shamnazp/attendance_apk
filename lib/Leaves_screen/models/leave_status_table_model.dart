class LeaveStatusTableModel {
  final String requested_date;
  final String leaveType;
  final String status;
  final String reason;
  final String? start_date;
  final String? end_date;

  LeaveStatusTableModel({
    required this.requested_date,
    required this.leaveType,
    required this.status,
    required this.reason,
    this.start_date,
    this.end_date,
  });
}
