import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Leaves_screen/view_models/leave_dashboard_vm.dart';
import 'package:ziya_attendence_app/constants/color_constants.dart';
import 'package:ziya_attendence_app/constants/text_constants.dart';

class LeaveFormDatePicker extends StatelessWidget {
  final String hint;
  final DateTime? selectedDate;
  final Function(DateTime) onDatePicked;
  final bool isFromDate;
  final DateTime? fromDate;

  const LeaveFormDatePicker({
    super.key,
    required this.hint,
    required this.selectedDate,
    required this.onDatePicked,
    required this.isFromDate,
    this.fromDate,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: AppColors.black26,
      color: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
      child: InkWell(
        borderRadius: BorderRadius.circular(10.r),
        onTap: () async {
          if (!isFromDate && fromDate == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text(TextConstants.pleaseSelectFromDate)),
            );
            return;
          }

          final leaveStatusVM = Provider.of<LeaveDashboardViewModel>(
            context,
            listen: false,
          );

          final Set<DateTime> blockedDates = {};
          for (var leave in leaveStatusVM.leaveTable) {
            if (leave.status.toLowerCase() == "approved" &&
                leave.start_date != null &&
                leave.end_date != null) {
              try {
                final start = DateTime.parse(leave.start_date!);
                final end = DateTime.parse(leave.end_date!);
                for (
                  DateTime d = start;
                  !d.isAfter(end);
                  d = d.add(const Duration(days: 1))
                ) {
                  blockedDates.add(DateTime(d.year, d.month, d.day));
                }
              } catch (e) {
                debugPrint("⚠️ Invalid date format in leave: $e");
              }
            }
          }

          final now = DateTime.now();
          final firstDate = isFromDate ? now : (fromDate ?? now);
          final lastDate = DateTime(2027);

          bool isSelectable(DateTime date) {
            final day = DateTime(date.year, date.month, date.day);
            return !blockedDates.contains(day) &&
                !day.isBefore(now) &&
                day.weekday != DateTime.sunday;
          }

          DateTime initial = selectedDate ?? firstDate;
          if (!isSelectable(initial)) {
            for (
              DateTime d = firstDate;
              !d.isAfter(lastDate);
              d = d.add(const Duration(days: 1))
            ) {
              if (isSelectable(d)) {
                initial = d;
                break;
              }
            }
          }

          final picked = await showDatePicker(
            context: context,
            initialDate: initial,
            firstDate: firstDate,
            lastDate: lastDate,
            selectableDayPredicate: isSelectable,
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: const ColorScheme.light(
                    primary: AppColors.primaryBlue,
                    onPrimary: AppColors.white,
                    onSurface: AppColors.black87,
                  ),
                  dialogBackgroundColor: AppColors.white,
                  textButtonTheme: TextButtonThemeData(
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primaryBlue,
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20.r),
                  child: child!,
                ),
              );
            },
          );

          if (picked != null) onDatePicked(picked);
        },
        child: Container(
          height: 52.h,
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: Row(
            children: [
              Icon(
                Icons.calendar_month,
                color: AppColors.leaveFieldBlack,
                size: 22.sp,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  selectedDate == null
                      ? hint
                      : DateFormat(
                        TextConstants.dateFormat,
                      ).format(selectedDate!),
                  style: TextStyle(
                    color: AppColors.leaveFieldBlack,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
