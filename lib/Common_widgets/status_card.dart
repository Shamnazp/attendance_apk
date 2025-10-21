import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ziya_attendence_app/Constants/color_constants.dart';

class StatusCard extends StatelessWidget {
  final String title;
  final String value;
  final String subValue;
  final String subValue2;
  final String subtitle;
  final IconData icon;
  final Widget widget;
  final double minHeight;
  final double width;

  final Widget widget1;
  final Widget widget2;
  final Widget widget3;

  const StatusCard({
    super.key,
    this.title = '',
    this.value = '',
    this.subtitle = '',
    this.icon = Icons.info,
    this.widget = const SizedBox.shrink(),
    this.subValue = '',
    this.subValue2 = '',
    this.minHeight = 130,
    this.width = 165,
    this.widget1 = const SizedBox.shrink(),
    this.widget2 = const SizedBox.shrink(),
    this.widget3 = const SizedBox.shrink(),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width.w,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight.h),
        child: Card(
          color: AppColors.secondaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2.r),
          ),
          elevation: 2,
          child: Padding(
            padding: EdgeInsets.all(12.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Title + Icon
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                        softWrap: true,
                      ),
                    ),
                    Icon(
                      icon,
                      size: 20.sp,
                      color: AppColors.leavesOverviewIconClr,
                    ),
                  ],
                ),

                SizedBox(height: 5.h),
                widget1, // optional spacing widget

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        subValue,
                        style: TextStyle(fontSize: 10.sp),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                widget2, // optional spacing widget

                if (subValue2.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 2.h),
                    child: Text(
                      subValue2,
                      style: TextStyle(fontSize: 10.sp),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                SizedBox(height: 10.h),
                widget3, // optional spacing widget

                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey[600], fontSize: 10.sp),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: 4.h),

                widget, // custom widget like progress bar
              ],
            ),
          ),
        ),
      ),
    );
  }
}
