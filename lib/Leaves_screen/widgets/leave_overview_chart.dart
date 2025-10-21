import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ziya_attendence_app/Common_widgets/buildColorCode.dart';
import 'package:ziya_attendence_app/constants/color_constants.dart';
import 'package:ziya_attendence_app/constants/text_constants.dart';

class LeaveOverviewChart extends StatelessWidget {
  final int approved;
  final int pending;
  final int rejected;
  final int notTaken;
  final int totalUsed;
  final int remaining;

  const LeaveOverviewChart({
    super.key,
    required this.approved,
    required this.pending,
    required this.rejected,
    required this.notTaken,
    required this.totalUsed,
    required this.remaining,
  });

  @override
  Widget build(BuildContext context) {
    final List<int> values = [approved, pending, rejected, notTaken];
    final List<String> labels = ['A', 'P', 'R', 'N'];
    final List<Color> colors = [
      AppColors.approved,
      AppColors.pending,
      AppColors.rejected,
      AppColors.notTaken,
    ];

    final double maxValue =
        values.isEmpty ? 1 : values.reduce((a, b) => a > b ? a : b).toDouble();

    return LayoutBuilder(
      builder: (context, constraints) {
        final double chartHeight = constraints.maxWidth * 0.40;
        final double barWidth = constraints.maxWidth * 0.08;

        return Card(
          elevation: 2,
          color: AppColors.secondaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      TextConstants.leaveOverview,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      TextConstants.leaveDistribution,
                      style: TextStyle(fontSize: 12.sp),
                    ),
                  ],
                ),
                SizedBox(height: 26.h),

                // Legend
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Column(
                      children: [
                        buildColorCode(
                          textSize: 9.sp,
                          height: 12.h,
                          width: 12.w,
                          AppColors.approved,
                          TextConstants.approved,
                        ),
                        SizedBox(height: 10.h),
                        buildColorCode(
                          textSize: 9.sp,
                          height: 12.h,
                          width: 12.w,
                          AppColors.pending,
                          TextConstants.pending,
                        ),
                      ],
                    ),
                    SizedBox(width: 20.w),
                    Column(
                      children: [
                        buildColorCode(
                          textSize: 9.sp,
                          height: 12.h,
                          width: 12.w,
                          AppColors.rejected,
                          TextConstants.rejected,
                        ),
                        SizedBox(height: 10.h),
                        buildColorCode(
                          textSize: 9.sp,
                          height: 12.h,
                          width: 12.w,
                          AppColors.notTaken,
                          TextConstants.notTaken,
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 20.h),

                // Bar Chart
                SizedBox(
                  height: chartHeight,
                  child: BarChart(
                    BarChartData(
                      maxY: maxValue == 0 ? 1 : maxValue,
                      borderData: FlBorderData(show: false),
                      gridData: FlGridData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              int index = value.toInt();
                              if (index >= 0 && index < labels.length) {
                                return Text(
                                  labels[index],
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                      ),
                      barGroups: List.generate(values.length, (i) {
                        return BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: values[i].toDouble(),
                              width: barWidth,
                              color: colors[i],
                              borderRadius: BorderRadius.zero,
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                const Divider(),

                // Footer Stats
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildFooterStat(TextConstants.totalDays, totalUsed),
                    _buildFooterStat(TextConstants.remaining, remaining),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFooterStat(String label, int value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11.sp)),
        Text('$value', style: TextStyle(fontSize: 11.sp)),
      ],
    );
  }
}
