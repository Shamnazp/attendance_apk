import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Overview_section/view_models/overview_section_vm.dart';
import 'package:ziya_attendence_app/constants/color_constants.dart';
import 'package:ziya_attendence_app/constants/text_constants.dart';

class OverviewSection extends StatelessWidget {
  const OverviewSection({super.key});

  Widget _buildCard(String label, String count, Color color) {
    return Expanded(
      child: Card(
        color: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        elevation: 3,
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 12.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                count,
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OverviewViewModel>(
      builder: (context, vm, child) {
        if (vm.isLoading) {
          return const Center(child: CupertinoActivityIndicator(radius: 15));
        }

        if (vm.error.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  vm.error,
                  style: TextStyle(
                    color: AppColors.errorColor,
                    fontSize: 14.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 8.h,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                  ),
                  onPressed: () => vm.fetchOverview(),
                  icon: const Icon(
                    Icons.refresh,
                    color: AppColors.progressColor,
                  ),
                  label: const Text(
                    TextConstants.retry,
                    style: TextStyle(color: AppColors.progressColor),
                  ),
                ),
              ],
            ),
          );
        }

        final data = vm.overviewData;

        return Row(
          children: [
            _buildCard(
              TextConstants.presence,
              data?.presence.toString() ?? "0",
              AppColors.presenceClr,
            ),
            SizedBox(width: 6.w),
            _buildCard(
              TextConstants.absence,
              data?.absence.toString() ?? "0",
              AppColors.absenceClr,
            ),
            SizedBox(width: 6.w),
            _buildCard(
              TextConstants.leaves,
              data?.leaves.toString() ?? "0",
              AppColors.leavesClr,
            ),
          ],
        );
      },
    );
  }
}
