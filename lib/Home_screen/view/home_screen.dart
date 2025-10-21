import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Api_service/token_utils/token_expiry_handler.dart';
import 'package:ziya_attendence_app/Attendance_screen/view_models/attendance_vm.dart';
import 'package:ziya_attendence_app/Authentication/view_models/login_viewmodel.dart';
import 'package:ziya_attendence_app/Check_in-out_section/view_models/checkInOut_card_vm.dart';
import 'package:ziya_attendence_app/Check_in-out_section/widgets/checkin_card.dart';
import 'package:ziya_attendence_app/Holiday_list_screen/view_models/holiday_view_model.dart';
import 'package:ziya_attendence_app/Home_screen/app_bar/home_appBar_widget.dart';
import 'package:ziya_attendence_app/Leaves_screen/view_models/leave_dashboard_vm.dart';
import 'package:ziya_attendence_app/Notification/view_models/notification_vm.dart';
import 'package:ziya_attendence_app/Other_widgets/dashboard_views_Widgets/dashboard_grid.dart';
import 'package:ziya_attendence_app/Overview_section/view/overview_section.dart';
import 'package:ziya_attendence_app/Overview_section/view_models/overview_section_vm.dart';
import 'package:ziya_attendence_app/Profile_screen/view_models/ProfileViewModel.dart';
import 'package:ziya_attendence_app/constants/color_constants.dart';
import 'package:ziya_attendence_app/constants/text_constants.dart';
// ... (all other imports remain the same) ...

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return TextConstants.goodMorning;
    if (hour < 17) return TextConstants.goodAfternoon;
    return TextConstants.goodEvening;
  }

  // ... (The _refreshAllData method remains the same) ...

  Future<void> _refreshAllData(BuildContext context) async {
    final loginVM = context.read<LoginViewModel>();

    try {
      final validToken = await loginVM.getValidAccessToken();
      if (validToken == null) {
        TokenExpiryHandler.handleTokenExpired(loginVM, context: context);
        return;
      }

      // Refresh all ViewModels
      await context.read<ProfileViewModel>().loadProfile();
      await context.read<NotificationViewModel>().fetchNotifications();
      await context.read<OverviewViewModel>().fetchOverview();
      await context.read<AttendanceVM>().loadAttendance();
      await context.read<HolidayViewModel>().fetchHolidays();
      await context.read<LeaveDashboardViewModel>().fetchAllLeaveData();
      await context.read<CheckInOutCardController>().loadAttendance();

      debugPrint("✅ All dashboard data refreshed successfully!");
    } catch (e) {
      debugPrint("❌ Error refreshing dashboard: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(TextConstants.refreshFailed)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext rootContext) {
    // Renamed context to rootContext for clarity
    // 🛑 REMOVED: final profileVM = context.watch<ProfileViewModel>();

    return DefaultTabController(
      length: 4,
      child: SafeArea(
        child: Consumer<ProfileViewModel>(
          // ⬅️ WRAP THE WIDGET TREE WITH A CONSUMER
          builder: (context, profileVM, child) {
            final profile = profileVM.profile; // ✅ SAFE to read here

            return Scaffold(
              backgroundColor: AppColors.white,
              appBar: const HomeAppBarWidget(),
              body: RefreshIndicator(
                backgroundColor: AppColors.white,
                // Use the rootContext from the build method for refresh,
                // as it's sufficient to read the needed dependencies (LoginVM)
                onRefresh: () => _refreshAllData(rootContext),
                color: AppColors.black,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 10.h),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getGreeting(),
                              style: TextStyle(
                                color: AppColors.greyText,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 1.h),
                            Text(
                              profile?.name ??
                                  TextConstants
                                      .userName, // ✅ profile is now available
                              style: TextStyle(
                                color: AppColors.greyText,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20.h),
                        const CheckInCard(),
                        SizedBox(height: 10.h),
                        Text(
                          TextConstants.overView,
                          style: TextStyle(
                            color: AppColors.black,
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        const OverviewSection(),
                        SizedBox(height: 10.h),
                        Text(
                          TextConstants.dashboard,
                          style: TextStyle(
                            color: AppColors.black,
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        const DashboardGridView(),
                      ],
                    ),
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
