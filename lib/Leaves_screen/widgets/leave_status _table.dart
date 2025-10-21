import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Leaves_screen/models/leave_status_table_model.dart';
import 'package:ziya_attendence_app/Leaves_screen/view_models/leave_dashboard_vm.dart';
import 'package:ziya_attendence_app/constants/color_constants.dart';
import 'package:ziya_attendence_app/constants/text_constants.dart';

class LeaveStatusTable extends StatelessWidget {
  const LeaveStatusTable({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LeaveDashboardViewModel>(
      builder: (context, controller, child) {
        if (controller.isLoading) {
          return SizedBox(
            height: 220.h,
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        if (controller.error != null) {
          return SizedBox(
            height: 220.h,
            child: Center(
              child: Text(
                controller.error!,
                style: TextStyle(color: Colors.red, fontSize: 15.sp),
              ),
            ),
          );
        }

        if (controller.leaveTable.isEmpty) {
          return SizedBox(
            height: 220.h,
            child: Center(
              child: Text(
                TextConstants.noLeaveRecords,
                style: TextStyle(fontSize: 15.sp),
              ),
            ),
          );
        }

        List<LeaveStatusTableModel> sortedLeaveTable = [
          ...controller.leaveTable,
        ];
        sortedLeaveTable.sort((a, b) {
          DateTime dateA =
              DateTime.tryParse(a.requested_date) ??
              DateFormat(TextConstants.dateFormatAlt).parse(a.requested_date);
          DateTime dateB =
              DateTime.tryParse(b.requested_date) ??
              DateFormat(TextConstants.dateFormatAlt).parse(b.requested_date);
          return dateB.compareTo(dateA);
        });

        return Container(
          margin: EdgeInsets.symmetric(vertical: 18.h),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border.all(color: AppColors.tableBorder),
            borderRadius: BorderRadius.circular(10.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Table header
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(2.r),
                    topRight: Radius.circular(2.r),
                  ),
                  border: Border.all(color: AppColors.tableBorder),
                ),
                child: Table(
                  border: TableBorder(
                    horizontalInside: BorderSide(
                      color: AppColors.tableBorder,
                      width: 1.w,
                    ),
                    verticalInside: BorderSide(
                      color: AppColors.tableBorder,
                      width: 1.w,
                    ),
                  ),
                  columnWidths: const {
                    0: FlexColumnWidth(2),
                    1: FlexColumnWidth(2),
                    2: FlexColumnWidth(1.5),
                    3: FlexColumnWidth(2),
                  },
                  children: [
                    TableRow(
                      decoration: const BoxDecoration(color: AppColors.white),
                      children: [
                        _buildHeaderCell('Date'),
                        _buildHeaderCell('Type'),
                        _buildHeaderCell('Status'),
                        _buildHeaderCell('Reason'),
                      ],
                    ),
                  ],
                ),
              ),

              // Table body
              SizedBox(
                height: 180.h,
                child: SingleChildScrollView(
                  child: Table(
                    border: TableBorder(
                      horizontalInside: BorderSide(
                        color: AppColors.tableBorder,
                        width: 1.w,
                      ),
                      verticalInside: BorderSide(
                        color: AppColors.tableBorder,
                        width: 1.w,
                      ),
                      bottom: BorderSide(
                        color: AppColors.tableBorder,
                        width: 1.w,
                      ),
                    ),
                    columnWidths: const {
                      0: FlexColumnWidth(2),
                      1: FlexColumnWidth(2),
                      2: FlexColumnWidth(1.5),
                      3: FlexColumnWidth(2),
                    },
                    children: [
                      ...sortedLeaveTable.map((item) {
                        final fromToDate = _formatDateRange(
                          item.start_date ?? item.requested_date,
                          item.end_date ?? item.requested_date,
                        );

                        return TableRow(
                          decoration: const BoxDecoration(
                            color: AppColors.white,
                          ),
                          children: [
                            _buildDataCell(fromToDate),
                            _buildDataCell(item.leaveType),
                            _buildStatusCell(
                              item.status,
                              controller.getStatusColor(item.status),
                            ),
                            _buildDataCell(item.reason),
                          ],
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatDateRange(String from, String to) {
    try {
      final backendFormat = DateFormat(TextConstants.dateFormatBackend);
      final displayFormat = DateFormat(TextConstants.dateFormatDisplay);

      DateTime fromDate =
          DateTime.tryParse(from) ??
          DateFormat(
            TextConstants.dateFormatAlt,
          ).parse(from.replaceAll('/', '-'));
      DateTime toDate =
          DateTime.tryParse(to) ??
          DateFormat(
            TextConstants.dateFormatAlt,
          ).parse(to.replaceAll('/', '-'));

      if (fromDate.isAtSameMomentAs(toDate)) {
        return displayFormat.format(fromDate);
      } else {
        return "${displayFormat.format(fromDate)}${TextConstants.dateRangeSeparator}${displayFormat.format(toDate)}";
      }
    } catch (e) {
      return "$from${TextConstants.dateArrowSeparator}$to";
    }
  }

  Widget _buildHeaderCell(String text) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 18.h, horizontal: 14.w),
      height: 65.h,
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.w800,
          color: AppColors.tableHeaderBlue,
          fontSize: 14.sp,
          letterSpacing: 0.3,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildDataCell(String text) {
    return Container(
      height: 60.h,
      alignment: Alignment.center,
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: AppColors.tableBodyText,
          fontSize: 12.sp,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildStatusCell(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 14.w),
      height: 60.h,
      alignment: Alignment.center,
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: color,
          fontSize: 11.sp,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
