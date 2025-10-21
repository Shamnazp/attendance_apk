import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget buildColorCode(
  Color color,
  String value, {
  double height = 15, // default height
  double width = 15, // default width
  double textSize = 14, // default text size
}) {
  return Row(
    children: [
      Container(height: height.h, width: width.w, color: color),
      SizedBox(width: 5.w),
      Text(value, style: TextStyle(color: Colors.black, fontSize: textSize.sp)),
    ],
  );
}
