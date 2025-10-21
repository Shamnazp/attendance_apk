import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:ziya_attendence_app/Constants/color_constants.dart';
import 'package:ziya_attendence_app/Constants/text_constants.dart';
import 'package:ziya_attendence_app/Attendance_screen/models/attendance_model.dart';
import 'package:ziya_attendence_app/Attendance_screen/services/attendance_services.dart';

class AttendanceVM extends ChangeNotifier {
  late AttendanceService attendanceService;

  bool isLoading = false;
  String? error;

  Map<String, dynamic>? _rawData;
  List<AttendanceDay> _currentMonthDetails = [];
  AttendanceDay? selectedDayInfo;

  AttendanceVM({required this.attendanceService});

  Future<void> loadAttendance({DateTime? focusedDate}) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      _rawData = await attendanceService.fetchAttendanceReport();

      final date = focusedDate ?? DateTime.now();
      await updateMonth(date.year, date.month);
    } catch (e) {
      error = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> updateMonth(int year, int month) async {
    _currentMonthDetails = getMonthDetails(year, month);

    selectedDayInfo =
        _currentMonthDetails.isNotEmpty
            ? _currentMonthDetails[0]
            : AttendanceDay(
              date: DateTime(year, month, 1).toIso8601String(),
              status: 'absent',
              firstPunchIn: '-',
              lastPunchOut: '-',
              attendanceType: 'office',
              location: '-',
            );

    notifyListeners();
  }

  void selectDay(DateTime date) {
    selectedDayInfo = _currentMonthDetails.firstWhere(
      (e) {
        final eDate = DateTime.parse(e.date);
        return eDate.year == date.year &&
            eDate.month == date.month &&
            eDate.day == date.day;
      },
      orElse:
          () => AttendanceDay(
            date: date.toIso8601String(),
            status: 'absent',
            firstPunchIn: '-',
            lastPunchOut: '-',
            attendanceType: 'office',
            location: '-',
          ),
    );
    notifyListeners();
  }

  List<AttendanceDay> getMonthDetails(int year, int month) {
    if (_rawData == null) return [];
    final yearData = _rawData!['data']?[year.toString()];
    if (yearData == null) return [];
    final days = yearData[month.toString()] ?? [];
    return days
        .map<AttendanceDay>((json) => AttendanceDay.fromJson(json))
        .toList();
  }

  Map<DateTime, Color> getDateColors(int year, int month) {
    final colors = <DateTime, Color>{};
    final monthDetails = getMonthDetails(year, month);
    for (var day in monthDetails) {
      final date = DateTime.parse(day.date);
      colors[DateTime(date.year, date.month, date.day)] = statusColor(
        day.status,
      );
    }
    return colors;
  }

  Map<String, int> getSummary(int year, int month) {
    final summary = {
      TextConstants.presence: 0,
      TextConstants.absence: 0,
      TextConstants.leave: 0,
      TextConstants.late: 0,
    };
    final monthDetails = getMonthDetails(year, month);
    for (var day in monthDetails) {
      switch (day.status.toLowerCase()) {
        case 'present':
          summary[TextConstants.presence] =
              summary[TextConstants.presence]! + 1;
          break;
        case 'absent':
          summary[TextConstants.absence] = summary[TextConstants.absence]! + 1;
          break;
        case 'leave':
          summary[TextConstants.leave] = summary[TextConstants.leave]! + 1;
          break;
        case 'late':
          summary[TextConstants.late] = summary[TextConstants.late]! + 1;
          break;
      }
    }
    return summary;
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'present':
        return AppColors.presenceClr;
      case 'absent':
        return AppColors.absenceClr;
      case 'leave':
        return AppColors.leavesClr;
      case 'late':
        return AppColors.lateClr;
      default:
        return Colors.grey;
    }
  }

  Future<String> getAddressFromLatLng(String? latLng) async {
    if (latLng == null || !latLng.contains(',')) return latLng ?? "-";
    try {
      final parts = latLng.split(',');
      final double latitude = double.parse(parts[0].trim());
      final double longitude = double.parse(parts[1].trim());
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final addressParts =
            [
              place.subLocality,
              place.locality,
              place.administrativeArea,
            ].where((e) => e != null && e.isNotEmpty).toList();
        return addressParts.join(', ');
      } else {
        return latLng;
      }
    } catch (e) {
      return latLng;
    }
  }
}
