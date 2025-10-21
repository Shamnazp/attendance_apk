import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Notification/view_models/notification_vm.dart';
import 'package:ziya_attendence_app/Notification/widgets/notification_card.dart';
import 'package:ziya_attendence_app/constants/color_constants.dart';
import 'package:ziya_attendence_app/constants/text_constants.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<NotificationViewModel>(context);

    return ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(35.h),
          child: AppBar(
            automaticallyImplyLeading: false,
            backgroundColor: AppColors.white,
            elevation: 0,
            scrolledUnderElevation: 0,
            centerTitle: true,
            actions: [
              Padding(
                padding: EdgeInsets.only(right: 16.w),
                child: IconButton(
                  iconSize: 25.sp,
                  padding: EdgeInsets.all(8.w),
                  icon: const Icon(Icons.close, color: AppColors.black),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  TextConstants.notificationsTitle,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20.sp,
                    color: AppColors.black,
                  ),
                ),
              ),
              SizedBox(height: 10.h),
              Expanded(
                child: Builder(
                  builder: (_) {
                    if (vm.isLoading) {
                      return const Center(child: CupertinoActivityIndicator());
                    } else if (vm.error != null) {
                      return Center(
                        child: Text(
                          vm.error!,
                          style: TextStyle(
                            color: AppColors.errorRed,
                            fontSize: 15.sp,
                          ),
                        ),
                      );
                    } else {
                      return ListView.builder(
                        itemCount: vm.notifications.length,
                        itemBuilder: (context, index) {
                          final notification = vm.notifications[index];
                          return Dismissible(
                            key: Key(notification.id.toString()),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: EdgeInsets.symmetric(horizontal: 20.w),
                              child: Icon(
                                Icons.delete,
                                color: AppColors.greyIcon,
                              ),
                            ),
                            confirmDismiss: (_) async {
                              final removed = notification;
                              final removedIndex = index;

                              await vm.deleteNotification(removed);

                              if (!context.mounted) return false;

                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    backgroundColor: AppColors.snackBarBg,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16.r),
                                    ),
                                    margin: EdgeInsets.only(
                                      bottom: 16.h,
                                      left: 12.w,
                                      right: 12.w,
                                    ),
                                    content: Text(
                                      TextConstants.updateReverted,
                                      style: TextStyle(
                                        color: AppColors.white,
                                        fontSize: 15.sp,
                                      ),
                                    ),
                                    duration: const Duration(seconds: 3),
                                    action: SnackBarAction(
                                      label: TextConstants.undo,
                                      textColor: AppColors.white,
                                      onPressed: () async {
                                        await vm.restoreNotification(
                                          removed,
                                          removedIndex,
                                        );
                                      },
                                    ),
                                  ),
                                );

                              return false;
                            },
                            child: NotificationCard(notification: notification),
                          );
                        },
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
