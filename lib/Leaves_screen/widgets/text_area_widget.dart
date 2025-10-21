import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ziya_attendence_app/Constants/color_constants.dart';

class TextAreaWidget extends StatelessWidget {
  final TextEditingController controller;
  final String hint;

  const TextAreaWidget({
    super.key,
    required this.controller,
    this.hint = "Enter reason",
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.r)),
      child: Container(
        height: 120.h,
        padding: EdgeInsets.all(12.w),
        child: TextField(
          controller: controller,
          maxLines: null,
          expands: true,
          decoration: InputDecoration(hintText: hint, border: InputBorder.none),
          style: TextStyle(color: AppColors.leaveFieldBlack, fontSize: 14.sp),
        ),
      ),
    );
  }
}
