import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Check_in-out_section/views/face_verification_screen.dart';
import 'package:ziya_attendence_app/Constants/color_constants.dart';
import 'package:ziya_attendence_app/Constants/text_constants.dart';
import 'package:ziya_attendence_app/Check_in-out_section/view_models/checkInOut_card_vm.dart';
import 'package:ziya_attendence_app/Check_in-out_section/views/qr_verification_screen.dart';

class CheckOutDialog extends StatelessWidget {
  const CheckOutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CheckInOutCardController>(
      context,
      listen: false,
    );

    final isOnsite = provider.workMode.toLowerCase() == 'office';

    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _closeButton(context),
            Icon(
              Icons.warning_amber_rounded,
              size: 48.sp,
              color: AppColors.orange,
            ),
            SizedBox(height: 16.h),
            Text(
              TextConstants.doYouReallyWantToCheckout,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.orange,
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
              ),
            ),
            SizedBox(height: 24.h),
            Row(
              children: [
                Expanded(
                  child: _dialogButton(
                    label: TextConstants.updateTask,
                    color: AppColors.white,
                    textColor: AppColors.black,
                    onTap: () => Navigator.pop(context),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _dialogButton(
                    label: TextConstants.punchOut,
                    color: Colors.blue,
                    textColor: AppColors.selectedTextColor,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) =>
                                  isOnsite
                                      ? QrVerificationScreen(isCheckIn: false)
                                      : const FaceVerificationScreen(
                                        isCheckIn: false,
                                      ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _closeButton(BuildContext context) => Align(
    alignment: Alignment.topRight,
    child: GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Icon(Icons.close, color: AppColors.grey, size: 22.sp),
    ),
  );

  Widget _dialogButton({
    required String label,
    required Color color,
    required Color textColor,
    required VoidCallback onTap,
  }) => ElevatedButton(
    onPressed: onTap,
    style: ElevatedButton.styleFrom(
      backgroundColor: color,
      padding: EdgeInsets.symmetric(vertical: 14.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
    ),
    child: Text(label, style: TextStyle(color: textColor, fontSize: 14.sp)),
  );
}
