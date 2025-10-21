import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:ziya_attendence_app/Constants/color_constants.dart';
import 'package:ziya_attendence_app/Constants/text_constants.dart';
import 'package:ziya_attendence_app/Notification/view_models/notification_vm.dart';
import 'package:ziya_attendence_app/Notification/view/notification_screen.dart';
import 'package:ziya_attendence_app/Profile_screen/view_models/ProfileViewModel.dart';

class HomeAppBarWidget extends StatefulWidget implements PreferredSizeWidget {
  const HomeAppBarWidget({super.key});

  @override
  Size get preferredSize => Size.fromHeight(60.h);

  @override
  State<HomeAppBarWidget> createState() => _HomeAppBarWidgetState();
}

class _HomeAppBarWidgetState extends State<HomeAppBarWidget> {
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!_isLoaded && mounted) {
        final profileVM = Provider.of<ProfileViewModel>(context, listen: false);
        final notifVM = Provider.of<NotificationViewModel>(
          context,
          listen: false,
        );

        profileVM.loadProfile();
        await notifVM.fetchNotifications();

        if (mounted) _isLoaded = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.shortestSide >= 600;

    return Consumer2<ProfileViewModel, NotificationViewModel>(
      builder: (context, profileVM, notificationVM, child) {
        final profile = profileVM.profile;
        final hasNotifications = notificationVM.notifications.isNotEmpty;

        return SizedBox(
          height: widget.preferredSize.height,
          child: Row(
            children: [
              SizedBox(
                width: 0.7.sw + 8.w,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: widget.preferredSize.height,
                      width: 0.7.sw + 5.w,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.blue.shade900, Colors.green],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.horizontal(
                          right: Radius.circular(20.r),
                        ),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: Row(
                        children: [
                          Container(
                            height: 40.h,
                            width: 40.h,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5.r),
                            ),
                            child:
                                profile != null && profile.profilePic.isNotEmpty
                                    ? ClipRRect(
                                      borderRadius: BorderRadius.circular(5.r),
                                      child: Image.network(
                                        profile.profilePic,
                                        fit: BoxFit.cover,
                                        loadingBuilder: (
                                          context,
                                          child,
                                          loadingProgress,
                                        ) {
                                          if (loadingProgress == null) {
                                            return child;
                                          }
                                          return Shimmer.fromColors(
                                            baseColor: Colors.grey[300]!,
                                            highlightColor: Colors.grey[100]!,
                                            child: Container(
                                              width: 40.h,
                                              height: 40.h,
                                              color: Colors.white,
                                            ),
                                          );
                                        },
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                Icon(
                                                  Icons.person,
                                                  size: 24.sp,
                                                  color: Colors.grey,
                                                ),
                                      ),
                                    )
                                    : Shimmer.fromColors(
                                      baseColor: Colors.grey[300]!,
                                      highlightColor: Colors.grey[100]!,
                                      child: Container(
                                        width: 40.h,
                                        height: 40.h,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            5.r,
                                          ),
                                        ),
                                      ),
                                    ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  profile?.name ?? TextConstants.userName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: isTablet ? 10.sp : 14.sp,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.white,
                                  ),
                                ),
                                Text(
                                  profile?.designation ??
                                      TextConstants.userField,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 🔹 Logo
                    Positioned(
                      top: (widget.preferredSize.height / 2) - 18.h,
                      right: -15.w,
                      child: CircleAvatar(
                        backgroundImage: AssetImage(
                          TextConstants.ziyalogoImageUrl,
                        ),
                        radius: 19.r,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(width: 40.w),

              // 🔹 Notification Button
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(_createSlideRoute());
                },
                child: Container(
                  padding: EdgeInsets.all(5.w),
                  decoration: const BoxDecoration(
                    color: AppColors.buttonColor,
                    shape: BoxShape.circle,
                  ),
                  child: Stack(
                    alignment: Alignment.topRight,
                    children: [
                      Icon(
                        Icons.notifications,
                        size: 24.sp,
                        color: Colors.white,
                      ),

                      // 🔴 Show red dot only if notifications exist
                      if (hasNotifications)
                        Positioned(
                          right: 0,
                          child: Container(
                            width: 8.w,
                            height: 8.w,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Route _createSlideRoute() {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder:
          (context, animation, secondaryAnimation) =>
              const NotificationScreen(),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;
        final tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: curve));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
    );
  }
}
