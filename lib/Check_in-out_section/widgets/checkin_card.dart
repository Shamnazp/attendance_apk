import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Constants/color_constants.dart';
import 'package:ziya_attendence_app/Constants/text_constants.dart';
import 'package:ziya_attendence_app/Check_in-out_section/view_models/checkInOut_card_vm.dart';
import 'package:ziya_attendence_app/Check_in-out_section/views/face_verification_screen.dart';
import 'package:ziya_attendence_app/Check_in-out_section/views/qr_verification_screen.dart';

import 'package:ziya_attendence_app/Check_in-out_section/widgets/common/check-in-out_button.dart';
import 'package:ziya_attendence_app/Check_in-out_section/widgets/dialogs/checkin_dialog.dart';
import 'package:ziya_attendence_app/Check_in-out_section/widgets/dialogs/checkout_dialog.dart';

class CheckInCard extends StatefulWidget {
  const CheckInCard({super.key});

  @override
  State<CheckInCard> createState() => _CheckInCardState();
}

class _CheckInCardState extends State<CheckInCard> {
  bool _isInitLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<CheckInOutCardController>(
        context,
        listen: false,
      );
      await provider.loadAttendance();
      if (mounted) setState(() => _isInitLoading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CheckInOutCardController>(
      builder: (context, provider, child) {
        final isLoading = _isInitLoading || provider.isLoading;

        return Stack(
          children: [
            Card(
              color: AppColors.checkInCardBackground.withOpacity(0.8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
              elevation: 2,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatusText(provider),
                    SizedBox(height: 8.h),
                    _buildLocationStatus(provider),
                    SizedBox(height: 15.h),
                    Row(
                      children: [
                        Expanded(
                          child: CheckInOutButton(
                            label: TextConstants.punchIn,
                            icon: Icons.input,
                            enabled: provider.canPunchIn,
                            onTap: () => _handlePunchIn(context, provider),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: CheckInOutButton(
                            label: TextConstants.punchOut,
                            icon: Icons.output,
                            enabled: provider.canPunchOut,
                            onTap: () => _handlePunchOut(context, provider),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (isLoading)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.loadingCir,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: const Center(
                    child: CupertinoActivityIndicator(radius: 8),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildStatusText(CheckInOutCardController provider) {
    if (provider.isNotCheckedIn) {
      return Text(
        TextConstants.haventCheckedText,
        style: TextStyle(color: AppColors.red, fontSize: 16.sp),
      );
    } else if (provider.isCheckedIn) {
      return Text(
        '"${TextConstants.checkedInAt} ${provider.checkInTime ?? "--:--"}"',
        style: TextStyle(
          color: AppColors.green,
          fontWeight: FontWeight.w500,
          fontSize: 16.sp,
        ),
      );
    } else if (provider.isCheckedOut) {
      return Text(
        '"${TextConstants.checkedOutAt} ${provider.checkOutTime ?? "--:--"}"',
        style: TextStyle(
          color: AppColors.checkOutTextClr,
          fontSize: 16.sp,
          fontWeight: FontWeight.w500,
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildLocationStatus(CheckInOutCardController provider) {
    final record = provider.todayRecord;
    if (record == null) return const SizedBox.shrink();

    final displayLocation =
        provider.location.isNotEmpty
            ? provider.location
            : (record.location != null && record.location!.trim().isNotEmpty
                ? record.location!
                : TextConstants.unknownLocation);

    final isOnsite = (record.attendanceType?.toLowerCase() == 'office');

    return Row(
      children: [
        Icon(Icons.location_on, color: AppColors.locationIcon, size: 18.sp),
        SizedBox(width: 4.w),
        Flexible(
          child: Text(
            displayLocation,
            style: TextStyle(fontSize: 13.sp),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(width: 6.w),
        Text(
          "(${isOnsite ? TextConstants.onsite : TextConstants.remote})",
          style: TextStyle(fontSize: 13.sp),
        ),
      ],
    );
  }

  Future<void> _handlePunchIn(
    BuildContext context,
    CheckInOutCardController provider,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => const CheckInDialog(),
    );
    if (result != true || !mounted) return;

    await provider.updateTodayRecord(isPunchIn: true);

    if (!mounted) return;

    final isOnsite =
        provider.todayRecord?.attendanceType?.toLowerCase() == 'office';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) =>
                isOnsite
                    ? QrVerificationScreen(isCheckIn: true)
                    : FaceVerificationScreen(isCheckIn: true),
      ),
    );
  }

  Future<void> _handlePunchOut(
    BuildContext context,
    CheckInOutCardController provider,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => const CheckOutDialog(),
    );
    if (result != true || !mounted) return;

    await provider.updateTodayRecord(isPunchIn: false);

    if (!mounted) return;

    final isOnsite =
        provider.todayRecord?.attendanceType?.toLowerCase() == 'office';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) =>
                isOnsite
                    ? QrVerificationScreen(isCheckIn: false)
                    : FaceVerificationScreen(isCheckIn: false),
      ),
    );
  }
}
