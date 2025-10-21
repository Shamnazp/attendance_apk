import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ziya_attendence_app/constants/color_constants.dart';
import 'package:ziya_attendence_app/constants/text_constants.dart';
import 'package:ziya_attendence_app/Home_screen/bottom_navigation/bottom_navigationBar.dart';

class AccountVerifiedScreen extends StatefulWidget {
  const AccountVerifiedScreen({super.key});

  @override
  State<AccountVerifiedScreen> createState() => _AccountVerifiedScreenState();
}

class _AccountVerifiedScreenState extends State<AccountVerifiedScreen> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => BottomNavigation()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            /// Stars + Check Icon
            Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  TextConstants.starImage,
                  width: 250.w,
                  height: 250.h,
                  fit: BoxFit.contain,
                ),

                Positioned(
                  bottom: 20.h,
                  child: Container(
                    padding: EdgeInsets.all(20.w),
                    decoration: const BoxDecoration(
                      color: AppColors.successGreen,
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(
                      // Replaced Icon with Image.asset
                      TextConstants.checkIcon, // The image path constant
                      width:
                          50.sp, // Set the size to match the previous Icon size
                      height: 50.sp,
                      color:
                          AppColors
                              .white, // Color the PNG white (if it's a simple, single-color image)
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 20.h),

            /// Title
            Text(
              TextConstants.accountVerified,
              style: TextStyle(
                fontSize: 28.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.acVerifiedClr,
              ),
            ),

            SizedBox(height: 8.h),

            /// Description
            Text(
              TextConstants.accountVerifiedMsg,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.acVerifiedMsgClr,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
