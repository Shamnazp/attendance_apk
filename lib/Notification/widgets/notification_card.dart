import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:ziya_attendence_app/Notification/models/notification_model.dart';
import '../../Constants/color_constants.dart';

class NotificationCard extends StatelessWidget {
  final NotificationModel notification;

  const NotificationCard({super.key, required this.notification});
  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final notificationDate = DateTime(
      timestamp.year,
      timestamp.month,
      timestamp.day,
    );

    if (notificationDate.isAtSameMomentAs(today)) {
      return DateFormat('hh:mm a').format(timestamp);
    } else if (notificationDate.isAtSameMomentAs(yesterday)) {
      return "Yesterday";
    } else {
      return DateFormat('MMM dd, yyyy').format(timestamp);
    }
  }

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;

    switch (notification.type.toLowerCase()) {
      case 'missed punch':
      case 'missed punch in':
        icon = Icons.close;
        color = AppColors.errorRed;
        break;
      case 'late':
        icon = Icons.alarm;
        color = AppColors.warningOrange;
        break;
      case 'approval':
        icon = Icons.check_circle;
        color = AppColors.successGreen;
        break;
      case 'rejection':
        icon = Icons.remove_circle_outline;
        color = AppColors.errorRed;
        break;
      case 'removal':
        icon = Icons.person_off;
        color = AppColors.errorRed;
        break;
      case 'reactivation':
        icon = Icons.person_add_alt_1;
        color = AppColors.successGreen;
        break;
      case 'update':
        icon = Icons.info_outline;
        color = Colors.blue.shade700;
        break;
      default:
        icon = Icons.notifications;
        color = Colors.grey;
    }

    final formattedTime = _formatTimestamp(notification.timestamp.toLocal());

    return Card(
      color: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 2.h),
        padding: EdgeInsets.all(12.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24.sp),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: color,
                            fontSize: 15.sp,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        formattedTime,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    notification.message,
                    style: TextStyle(fontSize: 13.sp, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
