import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:ziya_attendence_app/Constants/color_constants.dart';
import 'package:ziya_attendence_app/Constants/text_constants.dart';
import 'package:ziya_attendence_app/Attendance_screen/view_models/attendance_vm.dart';
import 'package:ziya_attendence_app/Common_widgets/dottedDivider.dart';
import 'buildCheckInfoWidget.dart';
import 'buildInfoBox.dart';
import 'buildTagBox.dart';

class SelectedDayDetails extends StatelessWidget {
  final AttendanceVM vm;
  const SelectedDayDetails({required this.vm, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final day = vm.selectedDayInfo!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          DateFormat('MMMM dd, yyyy').format(DateTime.parse(day.date)),
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20.sp),
        ),
        SizedBox(height: 6.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(TextConstants.status, style: TextStyle(fontSize: 15.sp)),
            Chip(
              label: Text(
                day.status[0].toUpperCase() + day.status.substring(1),
                style: TextStyle(
                  color: vm.statusColor(day.status),
                  fontSize: 13.sp,
                ),
              ),
              backgroundColor: vm.statusColor(day.status).withOpacity(0.3),
              side: BorderSide.none,
            ),
          ],
        ),
        SizedBox(height: 7.h),
        dottedDivider(context),
        SizedBox(height: 12.h),
        Row(
          children: [
            buildCheckInfo(
              Icons.alarm_on,
              TextConstants.checkIn,
              day.firstPunchIn ?? "-",
              AppColors.presenceClr,
            ),
            const Spacer(),
            Row(
              children: [
                SizedBox(width: 50.w, child: Divider(thickness: 1.2)),
                Icon(Icons.arrow_forward_ios, size: 16.sp, color: Colors.grey),
              ],
            ),
            const Spacer(),
            buildCheckInfo(
              Icons.alarm_off,
              TextConstants.checkOut,
              day.lastPunchOut ?? "-",
              AppColors.presenceClr,
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            buildTagBox(
              TextConstants.workMode,
              day.attendanceType?.toUpperCase() ?? 'OFFICE',
              AppColors.tagOfficeBg,
              AppColors.tagOfficeText,
            ),
            const Spacer(),
            buildTagBox(
              TextConstants.verification,
              (day.attendanceType?.toLowerCase() == 'office')
                  ? 'QR'
                  : TextConstants.selfie,
              (day.attendanceType?.toLowerCase() == 'office')
                  ? AppColors.tagQrBg
                  : AppColors.tagSelfieBg,
              (day.attendanceType?.toLowerCase() == 'office')
                  ? AppColors.tagQrText
                  : AppColors.tagSelfieText,
            ),
          ],
        ),
        SizedBox(height: 12.h),
        FutureBuilder<String>(
          future: vm.getAddressFromLatLng(day.location),
          builder: (context, snapshot) {
            String locationText = "-";
            if (snapshot.connectionState == ConnectionState.waiting)
              locationText = "Loading...";
            else if (snapshot.hasError)
              locationText = "Unable to fetch location";
            else if (snapshot.hasData)
              locationText = snapshot.data ?? "-";

            return buildInfoBox(
              icon: Icons.person_pin_circle_outlined,
              label: TextConstants.location,
              value: locationText,
              iconColor: Colors.red,
            );
          },
        ),
        SizedBox(height: 20.h),
      ],
    );
  }
}
