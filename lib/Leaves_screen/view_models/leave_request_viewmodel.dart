import 'dart:io';
import 'package:flutter/material.dart';
import 'package:ziya_attendence_app/Leaves_screen/models/leave_request_model.dart';
import 'package:ziya_attendence_app/Leaves_screen/service/leave_request_service.dart';

class LeaveRequestViewModel extends ChangeNotifier {
  final LeaveRequestService service;

  LeaveRequestViewModel({required this.service});

  bool _isSubmitting = false;
  String? _error;
  LeaveRequestModel? _response;

  // Form fields
  DateTime? fromDate;
  DateTime? toDate;
  String leaveType = '';
  File? attachment;

  bool get isSubmitting => _isSubmitting;
  String? get error => _error;
  LeaveRequestModel? get response => _response;

  void setFromDate(DateTime date) {
    fromDate = date;
    // Reset toDate if needed
    if (toDate != null && toDate!.isBefore(date)) toDate = null;
    notifyListeners();
  }

  void setToDate(DateTime date) {
    toDate = date;
    notifyListeners();
  }

  void setLeaveType(String type) {
    leaveType = type;
    notifyListeners();
  }

  void setAttachment(File file) {
    attachment = file;
    notifyListeners();
  }

  Future<bool> submitLeave({required String reason}) async {
    if (fromDate == null || toDate == null || leaveType.isEmpty) {
      _error = "Please fill all required fields";
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _error = null;
    notifyListeners();

    try {
      _response =
          await service.applyLeave(
                leaveType: leaveType,
                startDate: fromDate!.toIso8601String().split("T")[0],
                endDate: toDate!.toIso8601String().split("T")[0],
                reason: reason,
                attachment: attachment,
              )
              as LeaveRequestModel?;

      _isSubmitting = false;
      notifyListeners();
      return _response?.success ?? false;
    } catch (e) {
      _error = e.toString();
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }
}
