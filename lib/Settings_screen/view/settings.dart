import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Constants/color_constants.dart';
import 'package:ziya_attendence_app/Settings_screen/view/about_app_screen.dart';
import 'package:ziya_attendence_app/Settings_screen/view_models/SettingsViewModel.dart';
import 'package:ziya_attendence_app/Authentication/views/forgot_pass_screen.dart';
import 'package:ziya_attendence_app/Settings_screen/view/privacy_policy_screen.dart';
import 'package:ziya_attendence_app/Settings_screen/view/terms_conditions_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SettingsViewModel(),
      child: Consumer<SettingsViewModel>(
        builder: (context, settingsVM, child) {
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back, size: 22.sp, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(
                "Settings",
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              centerTitle: true,
            ),
            body: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "General",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Card(
                    color: AppColors.background,
                    child: Container(
                      padding: EdgeInsets.all(12.w),
                      child: Column(
                        children: [
                          _buildRow(
                            icon: LucideIcons.sun,
                            title: "Theme",
                            value: "Light",
                          ),
                          SizedBox(height: 20.h),
                          _buildRow(
                            icon: LucideIcons.languages,
                            title: "Language",
                            value: "ENG-IN",
                          ),
                          SizedBox(height: 20.h),
                          _buildRow(
                            icon: LucideIcons.userCheck,
                            title: "Account Status",
                            value: "Active",
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    "Privacy & Security",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  _buildTile(
                    icon: LucideIcons.mail,
                    title: "Email",
                    value:
                        settingsVM.isLoading
                            ? "Loading..."
                            : ("${settingsVM.email}" ?? "-"),
                    showArrow: false,
                  ),
                  SizedBox(height: 10.h),
                  _buildTile(
                    icon: LucideIcons.keyRound,
                    title: "Change Password",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ForgotPasswordView(),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    "About",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  _buildTile(
                    icon: LucideIcons.smartphone,
                    title: "About App",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return AboutUsScreen();
                          },
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 10.h),
                  _buildTile(
                    icon: LucideIcons.fileText,
                    title: "Terms & Conditions",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return TermsConditionsScreen();
                          },
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 10.h),
                  _buildTile(
                    icon: LucideIcons.shield,
                    title: "Privacy Policy",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return PrivacyPolicyScreen();
                          },
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 30.h),
                  SizedBox(
                    width: double.infinity,
                    height: 48.h,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      onPressed: () => settingsVM.logout(context),
                      icon: Icon(
                        LucideIcons.logOut,
                        size: 18.sp,
                        color: Colors.white,
                      ),
                      label: Text(
                        "Logout",
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18.sp, color: const Color(0xFF909090)),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            title,
            style: TextStyle(fontSize: 13.sp, color: const Color(0xFF909090)),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.sp,
            color: const Color(0xFF909090),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String title,
    String? value,
    bool showArrow = true,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.r)),
        child: Row(
          children: [
            Icon(icon, size: 18.sp, color: Colors.black54),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(fontSize: 13.sp, color: Colors.black87),
              ),
            ),
            if (value != null)
              Text(
                value,
                style: TextStyle(fontSize: 13.sp, color: Colors.black54),
              ),
            if (showArrow) ...[
              SizedBox(width: 5.w),
              Icon(Icons.arrow_forward_ios, size: 14.sp, color: Colors.black38),
            ],
          ],
        ),
      ),
    );
  }
}
