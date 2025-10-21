import 'package:flutter/material.dart';
import 'package:ziya_attendence_app/Constants/color_constants.dart';
import 'package:ziya_attendence_app/Leaves_screen/models/leave_dashboard_model.dart';
import 'package:ziya_attendence_app/Leaves_screen/models/leave_status_table_model.dart';
import 'package:ziya_attendence_app/leaves_screen/service/leave_dashboard_service.dart';

class LeaveDashboardViewModel extends ChangeNotifier {
  final LeaveDashboardService _service;

  static const int annualLeaveQuota = 30;

  LeaveDashboardViewModel({required LeaveDashboardService service})
    : _service = service;

  LeaveData _leaveData = LeaveData.empty();
  List<LeaveStatusTableModel> _leaveTable = [];
  bool _isLoading = true;
  String? _error;

  LeaveData get leaveData => _leaveData;
  List<LeaveStatusTableModel> get leaveTable => _leaveTable;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get approvedDays => _leaveData.approvedLeaves;
  int get pendingDays => _leaveData.pendingRequest;
  int get rejectedDays => _leaveData.rejectedLeaves;
  int get notTakenDays => _leaveData.notTakenLeaves;
  int get totalUsed => _leaveData.totalDaysUsed;
  int get remainingQuota => annualLeaveQuota - _leaveData.totalDaysUsed;

  Future<void> fetchAllLeaveData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _service.fetchLeaveDashboard(),
        _service.fetchLeaveRecords(),
      ]);

      _leaveData = results[0] as LeaveData;
      _leaveTable = results[1] as List<LeaveStatusTableModel>;
    } catch (e) {
      _error =
          "Error fetching leave data: ${e.toString().replaceAll('Exception: ', '')}";
      _leaveTable = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return AppColors.approved;
      case 'pending':
        return AppColors.pending;
      case 'rejected':
        return AppColors.rejected;
      case 'not taken':
        return Colors.grey;
      default:
        return Colors.black;
    }
  }
}
