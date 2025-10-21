import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../Constants/color_constants.dart';
import '../models/holiday_model.dart';

class HolidayCalendar extends StatelessWidget {
  final Map<DateTime, Color> dateColors;
  final List<HolidayModel> holidays;

  const HolidayCalendar({
    super.key,
    required this.dateColors,
    required this.holidays,
  });

  @override
  Widget build(BuildContext context) {
    // Map of date -> list of holidays
    final Map<DateTime, List<HolidayModel>> holidayMap = {};
    for (var h in holidays) {
      final date = DateTime(h.date.year, h.date.month, h.date.day);
      holidayMap.putIfAbsent(date, () => []).add(h);
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.calendarBorder, width: 2.w),
        borderRadius: BorderRadius.circular(6.r),
      ),
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
      child: TableCalendar(
        focusedDay: DateTime.now(),
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        headerVisible: true,
        startingDayOfWeek: StartingDayOfWeek.sunday,
        daysOfWeekHeight: 30.h,
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 13.sp,
          ),
          weekendStyle: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        headerStyle: HeaderStyle(
          titleCentered: false,
          formatButtonVisible: false,
          leftChevronVisible: false,
          rightChevronVisible: false,
          titleTextStyle: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        calendarStyle: CalendarStyle(
          outsideDaysVisible: false,
          isTodayHighlighted: false,
          defaultTextStyle: TextStyle(fontSize: 13.sp),
        ),
        calendarBuilders: CalendarBuilders(
          dowBuilder: (context, day) {
            if (day.weekday == DateTime.sunday) {
              return Center(
                child: Text(
                  DateFormat.E().format(day),
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            }
            return null;
          },
          defaultBuilder: (context, day, _) {
            final normalizedDay = DateTime(day.year, day.month, day.day);
            final color = dateColors[normalizedDay];
            final isSunday = day.weekday == DateTime.sunday;
            final holidayList = holidayMap[normalizedDay];

            return GestureDetector(
              onTapDown: (details) {
                if (holidayList == null || holidayList.isEmpty) return;

                final overlay = Overlay.of(context);
                final screenWidth = MediaQuery.of(context).size.width;

                final entry = OverlayEntry(
                  builder:
                      (context) => Positioned(
                        left: (details.globalPosition.dx - 75).clamp(
                          8.0,
                          screenWidth - 110,
                        ),
                        top: details.globalPosition.dy - 60,
                        child: Material(
                          color: Colors.transparent,
                          child: Container(
                            constraints: BoxConstraints(maxWidth: 150.w),
                            padding: EdgeInsets.all(8.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8.r),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 6,
                                  offset: Offset(2, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children:
                                  holidayList
                                      .map(
                                        (h) => Padding(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 4.h,
                                          ),
                                          child: Text(
                                            h.description,
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.bold,
                                              color: color ?? Colors.black87,
                                            ),
                                            textAlign: TextAlign.center,
                                            softWrap: true,
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 3,
                                          ),
                                        ),
                                      )
                                      .toList(),
                            ),
                          ),
                        ),
                      ),
                );

                overlay.insert(entry);

                // Auto remove after 2 seconds
                Future.delayed(const Duration(seconds: 2), () {
                  entry.remove();
                });
              },
              child: Container(
                margin: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: color ?? Colors.white,
                  borderRadius: BorderRadius.circular(6.r),
                  border: Border.all(color: Colors.grey.shade300, width: 1),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${day.day}',
                  style: TextStyle(
                    color: isSunday ? Colors.red : Colors.black,
                    fontWeight: FontWeight.w500,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
