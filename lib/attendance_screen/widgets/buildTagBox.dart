import 'package:flutter/material.dart';
import 'package:ziya_attendence_app/Constants/color_constants.dart';

Widget buildTagBox(String label, String value, Color bgColor, Color textColor) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 16),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      border: Border(left: BorderSide(color: AppColors.tagBorderClr, width: 2)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.black, fontSize: 15)),
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            color: bgColor,
          ),
          child: Text(
            value,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    ),
  );
}
