import 'package:flutter/material.dart';
import 'package:ziya_attendence_app/Constants/color_constants.dart';
import 'package:ziya_attendence_app/Holiday_list_screen/services/holiday_services.dart';
import 'package:ziya_attendence_app/Holiday_list_screen/models/holiday_model.dart';

class HolidayViewModel extends ChangeNotifier {
  final HolidayService apiService;
  String token;

  HolidayViewModel({required this.apiService, required this.token}) {
    if (token.isNotEmpty) fetchHolidays();
  }

  bool isLoading = false;
  List<HolidayModel> holidays = [];
  Map<DateTime, Color> dateColors = {};

  bool _disposed = false; // Track disposal

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// Update token dynamically from LoginViewModel
  void updateToken(String newToken) {
    if (token != newToken) {
      token = newToken;
      fetchHolidays();
      _safeNotifyListeners();
    }
  }

  Future<void> fetchHolidays() async {
    if (token.isEmpty) return;

    isLoading = true;
    _safeNotifyListeners();

    try {
      holidays = await apiService.fetchHolidays();
      _generateDateColors();
    } catch (e) {
      debugPrint('Error fetching holidays: $e');
    }

    isLoading = false;
    _safeNotifyListeners();
  }

  void _generateDateColors() {
    dateColors = {};
    for (var holiday in holidays) {
      Color color;
      switch (holiday.status.toLowerCase()) {
        case "public":
          color = AppColors.publicHclr;
          break;
        case "optional":
          color = AppColors.optionalHclr;
          break;
        case "company":
          color = AppColors.companyHclr;
          break;
        default:
          color = AppColors.grey;
      }

      dateColors[DateTime(
            holiday.date.year,
            holiday.date.month,
            holiday.date.day,
          )] =
          color;
    }
  }

  Map<DateTime, Color> getDateColors() => dateColors;

  int get totalHolidays => holidays.length;

  int get upcomingHolidaysThisMonth {
    final now = DateTime.now();
    return holidays
        .where(
          (h) =>
              h.date.year == now.year &&
              h.date.month == now.month &&
              h.date.isAfter(now),
        )
        .length;
  }

  /// Remaining working days in the current month (excluding Sundays and holidays)
  String get remainingWorkingDaysThisMonth {
    final now = DateTime.now();
    final currentMonth = now.month;
    final currentYear = now.year;

    final lastDayOfMonth = DateTime(currentYear, currentMonth + 1, 0);

    int count = 0;

    for (int day = now.day; day <= lastDayOfMonth.day; day++) {
      final date = DateTime(currentYear, currentMonth, day);

      // Skip Sundays
      if (date.weekday == DateTime.sunday) continue;

      // Skip holidays
      if (holidays.any(
        (h) =>
            h.date.year == date.year &&
            h.date.month == date.month &&
            h.date.day == date.day,
      ))
        continue;

      count++;
    }

    return count > 0
        ? "$count remaining working days"
        : "No remaining working days";
  }

  /// Safe notifyListeners to avoid calling after dispose
  void _safeNotifyListeners() {
    if (!_disposed) notifyListeners();
  }
}
