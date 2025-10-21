import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Constants/color_constants.dart';
import 'package:ziya_attendence_app/Attendance_screen/view_models/attendance_vm.dart';
import 'package:ziya_attendence_app/Attendance_screen/widgets/attendanceCalendar.dart';
import 'package:ziya_attendence_app/Attendance_screen/widgets/attendance_overview_section.dart';
import 'package:ziya_attendence_app/Attendance_screen/widgets/selected_day_details.dart';
import 'package:ziya_attendence_app/Constants/text_constants.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({Key? key}) : super(key: key);

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final ValueNotifier<DateTime> focusedDayNotifier = ValueNotifier(
    DateTime.now(),
  );
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Load attendance data using AttendanceVM without token
    Future.microtask(() {
      final vm = Provider.of<AttendanceVM>(context, listen: false);
      vm.loadAttendance(focusedDate: focusedDayNotifier.value);
    });
  }

  void _scrollToDetails() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Row(
          children: [
            IconButton(
              icon: Icon(Icons.arrow_back_ios, color: AppColors.black),
              onPressed: () => Navigator.pop(context),
            ),
            const Text(
              TextConstants.attendance,
              style: TextStyle(
                color: AppColors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        automaticallyImplyLeading: false,
      ),
      body: Consumer<AttendanceVM>(
        builder: (context, vm, _) {
          if (vm.isLoading) {
            return const Center(child: CupertinoActivityIndicator());
          }
          if (vm.error != null) {
            return Center(child: Text("Error: ${vm.error}"));
          }

          final focusedDay = focusedDayNotifier.value;
          final dateColors = vm.getDateColors(
            focusedDay.year,
            focusedDay.month,
          );
          final summary = vm.getSummary(focusedDay.year, focusedDay.month);

          return SingleChildScrollView(
            controller: _scrollController,
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AttendanceCalendar(
                  dateColors: dateColors,
                  focusedDayNotifier: focusedDayNotifier,
                  onDaySelected: (day) {
                    focusedDayNotifier.value = day;
                    vm.selectDay(day);
                    _scrollToDetails();
                  },
                  onMonthChanged: (year, month) {
                    vm.updateMonth(year, month);
                  },
                  enableNextMonth: false,
                ),
                SizedBox(height: 12.h),
                AttendanceOverviewSection(summary: summary),
                SizedBox(height: 20.h),
                if (vm.selectedDayInfo != null) SelectedDayDetails(vm: vm),
              ],
            ),
          );
        },
      ),
    );
  }
}
