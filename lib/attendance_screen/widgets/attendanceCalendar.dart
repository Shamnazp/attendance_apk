import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ziya_attendence_app/constants/color_constants.dart';

class AttendanceCalendar extends StatelessWidget {
  final Map<DateTime, Color> dateColors;
  final ValueNotifier<DateTime> focusedDayNotifier;
  final void Function(DateTime)? onDaySelected;
  final void Function(int year, int month)? onMonthChanged;
  final bool enableNextMonth;

  const AttendanceCalendar({
    Key? key,
    required this.dateColors,
    required this.focusedDayNotifier,
    this.onDaySelected,
    this.onMonthChanged,
    this.enableNextMonth = true,
  }) : super(key: key);

  static final DateTime _minDate = DateTime.utc(2020, 1, 1);
  static final DateTime _maxDate = DateTime.now();

  Future<void> _selectYear(BuildContext context, DateTime focusedDay) async {
    final pickedYear = await showDialog<int>(
      context: context,
      builder: (context) {
        final years = List.generate(
          _maxDate.year - _minDate.year + 1,
          (i) => _minDate.year + i,
        );

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          backgroundColor: AppColors.background,
          child: Container(
            padding: EdgeInsets.all(16.w),
            height: 400.h,
            width: 280.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Select Year",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20.sp,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, size: 22.sp),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                const Divider(height: 1),

                // List of years
                Expanded(
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: years.length,
                    itemBuilder: (context, index) {
                      final year = years[index];
                      final isSelected = year == focusedDay.year;

                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 4.h),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12.r),
                          onTap: () => Navigator.pop(context, year),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              vertical: 12.h,
                              horizontal: 8.w,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  isSelected
                                      ? Theme.of(
                                        context,
                                      ).colorScheme.primary.withOpacity(0.1)
                                      : Colors.transparent,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Center(
                              child: Text(
                                year.toString(),
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight:
                                      isSelected
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                  color:
                                      isSelected
                                          ? Theme.of(
                                            context,
                                          ).colorScheme.primary
                                          : Colors.black87,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (pickedYear != null) {
      int clampedMonth = focusedDay.month;
      if (enableNextMonth &&
          pickedYear == _maxDate.year &&
          clampedMonth > _maxDate.month) {
        clampedMonth = _maxDate.month;
      }
      final newFocusedDay = DateTime(pickedYear, clampedMonth, 1);
      focusedDayNotifier.value = newFocusedDay;
      if (onMonthChanged != null) onMonthChanged!(pickedYear, clampedMonth);
    }
  }

  void _changeMonth(int offset) {
    final focusedDay = focusedDayNotifier.value;
    final newMonth = DateTime(focusedDay.year, focusedDay.month + offset, 1);
    if (!enableNextMonth && newMonth.isAfter(_maxDate)) return;
    if (newMonth.isBefore(_minDate) || newMonth.isAfter(_maxDate)) return;

    focusedDayNotifier.value = newMonth;
    if (onMonthChanged != null) onMonthChanged!(newMonth.year, newMonth.month);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<DateTime>(
      valueListenable: focusedDayNotifier,
      builder: (context, focusedDay, _) {
        return Column(
          children: [
            // Month Selector
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300, width: 1.5.w),
                borderRadius: BorderRadius.circular(5.r),
              ),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 1.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.chevron_left, size: 22.sp),
                    onPressed: () => _changeMonth(-1),
                  ),
                  GestureDetector(
                    onTap: () => _selectYear(context, focusedDay),
                    child: Row(
                      children: [
                        Text(
                          DateFormat('MMMM yyyy').format(focusedDay),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16.sp,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Icon(Icons.arrow_drop_down, size: 22.sp),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.chevron_right, size: 22.sp),
                    onPressed: () => _changeMonth(1),
                  ),
                ],
              ),
            ),
            SizedBox(height: 2.h),

            // Calendar
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300, width: 1.5.w),
                borderRadius: BorderRadius.circular(8.r),
              ),
              padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
              child: TableCalendar(
                focusedDay: focusedDay,
                firstDay: _minDate,
                lastDay: _maxDate,
                headerVisible: false,
                startingDayOfWeek: StartingDayOfWeek.sunday,
                onPageChanged: (newFocusedDay) {
                  if (!enableNextMonth && newFocusedDay.isAfter(_maxDate))
                    return;
                  focusedDayNotifier.value = newFocusedDay;
                  if (onMonthChanged != null) {
                    onMonthChanged!(newFocusedDay.year, newFocusedDay.month);
                  }
                },
                onDaySelected: (selectedDay, focusedDay) {
                  if (!selectedDay.isAfter(DateTime.now()) &&
                      onDaySelected != null) {
                    onDaySelected!(selectedDay);
                  }
                },
                daysOfWeekStyle: DaysOfWeekStyle(
                  weekdayStyle: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 13.sp,
                  ),
                  weekendStyle: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 13.sp,
                  ),
                ),
                calendarBuilders: CalendarBuilders(
                  dowBuilder: (context, day) {
                    // Only Sunday red in header
                    if (day.weekday == DateTime.sunday) {
                      return Center(
                        child: Text(
                          DateFormat.E().format(day),
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 13.sp,
                          ),
                        ),
                      );
                    }
                    return null;
                  },
                  defaultBuilder: (context, day, _) {
                    final normalizedDay = DateTime(
                      day.year,
                      day.month,
                      day.day,
                    );
                    final color = dateColors[normalizedDay];
                    final isFuture = day.isAfter(DateTime.now());
                    final isSunday = day.weekday == DateTime.sunday;

                    return Container(
                      margin: EdgeInsets.all(2.w),
                      decoration: BoxDecoration(
                        color:
                            color ??
                            (isFuture ? Colors.grey.shade100 : Colors.white),
                        borderRadius: BorderRadius.circular(6.r),
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 1.2.w,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${day.day}',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color:
                              isFuture
                                  ? Colors.grey
                                  : color != null
                                  ? Colors.white
                                  : (isSunday ? Colors.red : Colors.black),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  },
                  disabledBuilder: (context, day, _) {
                    return Container(
                      margin: EdgeInsets.all(2.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6.r),
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 1.2.w,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${day.day}',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  },
                ),
                calendarStyle: CalendarStyle(
                  outsideDaysVisible: false,
                  isTodayHighlighted: false,
                  cellMargin: EdgeInsets.all(2.w),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
