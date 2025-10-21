import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ziya_attendence_app/Constants/color_constants.dart';
import 'package:ziya_attendence_app/Constants/text_constants.dart';
import 'buildOverviewCard.dart';
import 'buildPieChart.dart';

class AttendanceOverviewSection extends StatelessWidget {
  final Map<String, int> summary;
  const AttendanceOverviewSection({required this.summary, Key? key})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.secondaryColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  TextConstants.overView,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 20.sp,
                  ),
                ),
                Text(
                  TextConstants.totalDays,
                  style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                ),
              ],
            ),
          ),
          Row(
            children: [
              buildOverviewCard(
                TextConstants.presence,
                summary[TextConstants.presence].toString(),
                AppColors.presenceClr,
              ),
              buildOverviewCard(
                TextConstants.absence,
                summary[TextConstants.absence].toString(),
                AppColors.absenceClr,
              ),
              buildOverviewCard(
                TextConstants.leave,
                summary[TextConstants.leave].toString(),
                AppColors.leavesClr,
              ),
              buildOverviewCard(
                TextConstants.late,
                summary[TextConstants.late].toString(),
                AppColors.lateClr,
              ),
            ],
          ),
          SizedBox(height: 15.h),
          summary.values.every((v) => v == 0)
              ? Center(
                child: Text(
                  "No data available",
                  style: TextStyle(fontSize: 16.sp, color: Colors.grey),
                ),
              )
              : buildPieChart(summary),
          SizedBox(height: 15.h),
        ],
      ),
    );
  }
}
