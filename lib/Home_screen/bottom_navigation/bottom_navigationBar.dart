import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Constants/color_constants.dart';
import 'package:ziya_attendence_app/Constants/text_constants.dart';
import 'package:ziya_attendence_app/Holiday_list_screen/view/holiday_list_screen.dart';
import 'package:ziya_attendence_app/Home_screen/view/home_screen.dart';
import 'package:ziya_attendence_app/Leaves_screen/view/leaves_screen.dart';
import 'package:ziya_attendence_app/Profile_screen/view/profile_screen.dart';
import 'package:ziya_attendence_app/Profile_screen/view_models/ProfileViewModel.dart';

class BottomNavigation extends StatefulWidget {
  const BottomNavigation({super.key});

  @override
  State<BottomNavigation> createState() => _BottomNavigationState();
}

class _BottomNavigationState extends State<BottomNavigation> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomeScreen(),
    HolidayListScreen(),
    LeavesScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppColors.screenBackground,
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.buttonColor,
        unselectedItemColor: AppColors.unselectedIcon,
        selectedFontSize: 12.sp,
        unselectedFontSize: 12.sp,
        iconSize: 24.sp,
        onTap: (index) {
          setState(() {
            _currentIndex = index;

            // Load profile only when Profile tab is selected
            if (_currentIndex == 3) {
              final profileVM = Provider.of<ProfileViewModel>(
                context,
                listen: false,
              );
              profileVM.loadProfile();
            }
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded, size: 22.sp),
            label: TextConstants.homeLabel,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.checklist_sharp, size: 22.sp),
            label: TextConstants.historyLabel,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.arrow_circle_right, size: 22.sp),
            label: TextConstants.leaveLabel,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person, size: 22.sp),
            label: TextConstants.profileLabel,
          ),
        ],
      ),
    );
  }
}
