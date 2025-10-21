class LeaveData {
  final int totalTaken;
  final double approvalRate;
  final int pendingRequest;
  final int teamOnLeave;
  final List<int> quarterlyLeave;
  final int totalDaysUsed;
  final int leaveBalance;
  final int approvedLeaves;
  final int rejectedLeaves;
  final int upcomingLeaves;
  final String nextLeaveDate;
  final DateTime? upcomingStart;
  final DateTime? upcomingEnd;
  final String upcomingType;
  final String upcomingStatus;
  final int notTakenLeaves;

  LeaveData({
    required this.totalTaken,
    required this.approvalRate,
    required this.pendingRequest,
    required this.teamOnLeave,
    required this.quarterlyLeave,
    required this.totalDaysUsed,
    required this.leaveBalance,
    required this.approvedLeaves,
    required this.rejectedLeaves,
    required this.upcomingLeaves,
    required this.nextLeaveDate,
    required this.upcomingStart,
    required this.upcomingEnd,
    required this.upcomingType,
    required this.upcomingStatus,
    required this.notTakenLeaves,
  });

  factory LeaveData.empty() => LeaveData(
    totalTaken: 0,
    approvalRate: 0,
    pendingRequest: 0,
    teamOnLeave: 0,
    quarterlyLeave: [0, 0, 0, 0],
    totalDaysUsed: 0,
    leaveBalance: 0,
    approvedLeaves: 0,
    rejectedLeaves: 0,
    upcomingLeaves: 0,
    nextLeaveDate: "-",
    upcomingStart: null,
    upcomingEnd: null,
    upcomingType: '',
    upcomingStatus: '',
    notTakenLeaves: 0,
  );
}
