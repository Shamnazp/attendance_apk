import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Home_screen/bottom_navigation/bottom_navigationBar.dart';
import 'package:ziya_attendence_app/Profile_screen/view_models/ProfileViewModel.dart';
import 'package:ziya_attendence_app/Settings_screen/view/settings.dart';
import 'package:ziya_attendence_app/constants/color_constants.dart';
import 'package:ziya_attendence_app/constants/text_constants.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isLoaded) {
        Provider.of<ProfileViewModel>(context, listen: false).loadProfile();
        _isLoaded = true;
      }
    });
  }

  // 🔹 Slide Animation Route
  Route _createSlideRoute(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, animation, secondaryAnimation) => page,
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

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.shortestSide >= 600;

    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.whiteColor,
        body: Consumer<ProfileViewModel>(
          builder: (context, profileVM, child) {
            final profile = profileVM.profile;

            if (profileVM.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (profileVM.error != null) {
              return Center(
                child: Text(
                  '${TextConstants.errorPrefix}${profileVM.error}',
                  style: TextStyle(
                    color: AppColors.errorColor,
                    fontSize: 14.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
              );
            }

            if (profile == null) {
              return const Center(child: Text(TextConstants.noProfileData));
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(
                    height: 220.h,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        // 🔷 Background with gradient
                        Container(
                          height: 160.h,
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(
                                TextConstants.profileBackgroundImage,
                              ),
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.gradientBlue.withOpacity(0.2),
                                  AppColors.gradientGreen.withOpacity(0.4),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ),

                        // ⚙️ Settings Icon
                        Positioned(
                          top: 12.h,
                          right: 12.w,
                          child: CircleAvatar(
                            radius: 20.r,
                            backgroundColor: AppColors.whiteColor.withOpacity(
                              0.3,
                            ),
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () {
                                Navigator.of(context).push(
                                  _createSlideRoute(const SettingsScreen()),
                                );
                              },
                              icon: Icon(
                                Icons.settings,
                                size: 22.sp,
                                color: AppColors.whiteColor,
                              ),
                            ),
                          ),
                        ),

                        // 🧍 Avatar
                        Positioned(
                          bottom: 0,
                          left: 20.w,
                          child: CircleAvatar(
                            radius: 68.r,
                            backgroundColor: AppColors.whiteColor,
                            child: CircleAvatar(
                              radius: 65.r,
                              backgroundImage:
                                  (profile.profilePic.isNotEmpty)
                                      ? NetworkImage(profile.profilePic)
                                          as ImageProvider
                                      : const AssetImage(
                                        TextConstants.profileImageUrl,
                                      ),
                            ),
                          ),
                        ),

                        // 📝 Name & Designation
                        Positioned(
                          bottom: 70.h,
                          left: isTablet ? 120.w : 170.w,
                          right: 20.w,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile.name,
                                style: TextStyle(
                                  fontSize: isTablet ? 12.sp : 20.sp,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.whiteColor,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                profile.designation,
                                style: TextStyle(
                                  fontSize: isTablet ? 6.sp : 12.sp,
                                  color: AppColors.whiteColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20.h),

                  // 🧾 Info Card
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 20.w),
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.greyBorder),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Column(
                      children: [
                        profileRow(TextConstants.nameLabel, profile.name),
                        Divider(color: AppColors.greyBorder),
                        profileRow(
                          TextConstants.employeeIdLabel,
                          profile.employeeId,
                        ),
                        Divider(color: AppColors.greyBorder),
                        profileRow(
                          TextConstants.designationLabel,
                          profile.designation,
                        ),
                        Divider(color: AppColors.greyBorder),
                        profileRow(
                          TextConstants.departmentLabel,
                          profile.department,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20.h),

                  Image.asset(
                    TextConstants.profileMultitaskImg,
                    height: 200.h,
                    fit: BoxFit.contain,
                  ),
                  SizedBox(height: 20.h),

                  // 🚀 Start Work Button
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BottomNavigation(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.buttonColor,
                      padding: EdgeInsets.symmetric(
                        horizontal: 60.w,
                        vertical: 12.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    child: Text(
                      TextConstants.startWork,
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: AppColors.whiteColor,
                      ),
                    ),
                  ),

                  SizedBox(height: 20.h),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget profileRow(String title, String? value) {
    final display =
        (value != null && value.isNotEmpty)
            ? value
            : TextConstants.placeholderDash;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              '$title :',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.sp),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              display,
              style: TextStyle(color: AppColors.textGrey, fontSize: 14.sp),
            ),
          ),
        ],
      ),
    );
  }
}
