import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Common_widgets/status_card.dart';
import 'package:ziya_attendence_app/Leaves_screen/view_models/leave_dashboard_vm.dart';
import 'package:ziya_attendence_app/Leaves_screen/widgets/leave_overview_chart.dart';
import 'package:ziya_attendence_app/constants/color_constants.dart';
import 'package:ziya_attendence_app/constants/text_constants.dart';
import 'package:ziya_attendence_app/leaves_screen/widgets/leave_status%20_table.dart';

class LeaveDashboardScreen extends StatelessWidget {
  const LeaveDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LeaveDashboardViewModel>(
      builder: (context, dashVM, child) {
        if (dashVM.isLoading) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(child: CupertinoActivityIndicator()),
          );
        }

        final data = dashVM.leaveData;
        final bool hasChartData = data.quarterlyLeave.length >= 4;

        final int chartApprovedRecords =
            hasChartData ? data.quarterlyLeave[0] : 0;
        final int chartRejectedRecords =
            hasChartData ? data.quarterlyLeave[1] : 0;
        final int chartPendingRecords =
            hasChartData ? data.quarterlyLeave[2] : 0;
        final int chartNotTaken = hasChartData ? data.quarterlyLeave[3] : 0;

        return Scaffold(
          backgroundColor: AppColors.white,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 10.h,
                    crossAxisSpacing: 10.w,
                    childAspectRatio: 1.3,
                    children: [
                      StatusCard(
                        widget: LinearPercentIndicator(
                          lineHeight: (ScreenUtil().screenWidth * 0.022).clamp(
                            5.0,
                            10.0,
                          ),
                          percent:
                              data.totalTaken /
                              (data.totalTaken + dashVM.remainingQuota),
                          backgroundColor: AppColors.progressTrackColor,
                          progressColor: AppColors.progressColor,
                          barRadius: Radius.circular(10.r),
                          padding: EdgeInsets.zero,
                          animation: true,
                          animationDuration: 500,
                        ),
                        title: TextConstants.totalLeaveTaken,
                        value: "${data.totalTaken} days",
                        subtitle:
                            "${dashVM.remainingQuota} ${TextConstants.remainingDaysThisYear}",
                        icon: Icons.article_outlined,
                      ),
                      StatusCard(
                        title: TextConstants.pendingRequest,
                        value: "${data.pendingRequest} leaves",
                        subtitle: TextConstants.pendingApproval,
                        icon: Icons.hourglass_top_outlined,
                        widget: const SizedBox.shrink(),
                      ),
                      StatusCard(
                        title: TextConstants.approvedLeaves,
                        value: "${data.approvedLeaves} leaves",
                        subtitle: TextConstants.approvedByManager,
                        icon: Icons.check_circle_outline,
                        widget: const SizedBox.shrink(),
                      ),
                      StatusCard(
                        title: TextConstants.rejectedLeaves,
                        value: "${data.rejectedLeaves} leaves",
                        subtitle: TextConstants.rejectedRequests,
                        icon: Icons.cancel_outlined,
                        widget: const SizedBox.shrink(),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  LeaveOverviewChart(
                    approved: chartApprovedRecords,
                    pending: chartPendingRecords,
                    rejected: chartRejectedRecords,
                    notTaken: chartNotTaken,
                    totalUsed: data.totalDaysUsed,
                    remaining: dashVM.remainingQuota,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    TextConstants.leaveDaysTaken,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                      color: AppColors.black87,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  const LeaveStatusTable(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
