import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Authentication/view_models/login_viewmodel.dart';
import 'package:ziya_attendence_app/Holiday_list_screen/view/holiday_list_screen.dart';
import 'package:ziya_attendence_app/Attendance_screen/view/attendance_screen.dart';
import 'package:ziya_attendence_app/Home_screen/Dashboard/dashboard_model/dashboard_model.dart';
import 'package:ziya_attendence_app/constants/color_constants.dart';
import 'package:ziya_attendence_app/constants/text_constants.dart';
import 'package:ziya_attendence_app/leaves_screen/view/leaves_screen.dart';

class DashboardController extends ChangeNotifier {
  final List<DashboardItem> _items = [
    DashboardItem(
      label: TextConstants.attendanceLabel,
      icon: Icons.calendar_month,
      color: AppColors.dashboardAttendanceColor,
    ),
    DashboardItem(
      label: TextConstants.leavesLabel,
      icon: Icons.logout,
      color: AppColors.dashboardLeavesColor,
    ),
    DashboardItem(
      label: TextConstants.holidayListLabel,
      icon: Icons.checklist_sharp,
      color: AppColors.dashboardHolidayColor,
    ),
    DashboardItem(
      label: TextConstants.leaveStatusLabel,
      icon: Icons.pie_chart,
      color: AppColors.dashboardLeavesStatusColor,
    ),
    DashboardItem(
      label: TextConstants.payslipLabel,
      icon: Icons.my_library_books,
      color: AppColors.dashboardPayslipColor,
    ),
    DashboardItem(
      label: TextConstants.reportsLabel,
      icon: Icons.show_chart,
      color: AppColors.dashboardReportsColor,
    ),
  ];

  List<DashboardItem> get items => _items;

  void onItemTap(BuildContext context, String label) {
    Widget page;

    switch (label) {
      case TextConstants.attendanceLabel:
        final loginVM = Provider.of<LoginViewModel>(context, listen: false);
        final token = loginVM.token ?? '';
        page = AttendanceScreen();
        break;
      case TextConstants.leavesLabel:
        page = const LeavesScreen();
        break;
      case TextConstants.holidayListLabel:
        page = const HolidayListScreen();
        break;
      // Add other cases if needed...
      default:
        return;
    }

    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }
}
