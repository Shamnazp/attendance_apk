import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ziya_attendence_app/Constants/color_constants.dart';

class CheckInOutButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const CheckInOutButton({
    super.key,
    required this.label,
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: enabled ? onTap : null,
      icon: Icon(
        icon,
        size: 18.sp,
        color: enabled ? AppColors.white : AppColors.grey,
      ),
      label: Text(
        label,
        style: TextStyle(
          color: enabled ? AppColors.white : AppColors.grey,
          fontSize: 14.sp,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor:
            enabled ? AppColors.buttonColor : AppColors.secondaryButton,
        minimumSize: Size(double.infinity, 45.h),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      ),
    );
  }
}
