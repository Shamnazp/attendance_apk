import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ziya_attendence_app/Constants/color_constants.dart';

class LeaveTypePicker extends StatelessWidget {
  final String selectedType;
  final Function(String) onSelected;

  const LeaveTypePicker({
    super.key,
    required this.selectedType,
    required this.onSelected,
  });

  void _showLeaveTypePopup(BuildContext context) {
    final leaveTypes = [
      "Sick leave",
      "Casual leave",
      "Annual leave",
      "Maternity leave",
    ];

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          backgroundColor: Colors.white,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children:
                leaveTypes
                    .map(
                      (type) => ListTile(
                        title: Text(type),
                        onTap: () {
                          onSelected(type);
                          Navigator.pop(context);
                        },
                      ),
                    )
                    .toList(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.r)),
      child: InkWell(
        onTap: () => _showLeaveTypePopup(context),
        child: Container(
          height: 50.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                selectedType.isEmpty ? "Select leave type" : selectedType,
                style: TextStyle(
                  color: AppColors.leaveFieldBlack,
                  fontWeight: FontWeight.w400,
                  fontSize: 14.sp,
                ),
              ),
              Icon(Icons.arrow_drop_down, color: AppColors.leaveFieldBlack),
            ],
          ),
        ),
      ),
    );
  }
}
