import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Home_screen/bottom_navigation/bottom_navigationBar.dart';
import 'package:ziya_attendence_app/Leaves_screen/view/leave_dashboard_view.dart';
import 'package:ziya_attendence_app/Leaves_screen/view/leave_request_view.dart';
import 'package:ziya_attendence_app/Leaves_screen/view_models/leave_dashboard_vm.dart';
import 'package:ziya_attendence_app/constants/color_constants.dart';
import 'package:ziya_attendence_app/constants/text_constants.dart';
import 'package:ziya_attendence_app/leaves_screen/service/leave_dashboard_service.dart';

class LeavesScreen extends StatefulWidget {
  const LeavesScreen({super.key});

  @override
  State<LeavesScreen> createState() => _LeavesScreenState();
}

class _LeavesScreenState extends State<LeavesScreen> {
  int selectedIndex = 0;

  late final List<Widget> screens;
  @override
  void initState() {
    super.initState();
    screens = const [LeaveDashboardScreen(), LeavesRequestScreen()];
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LeaveDashboardViewModel>(
      create: (BuildContext providerContext) {
        final dioClient = Provider.of<DioClient>(
          providerContext,
          listen: false,
        );
        final leaveService = LeaveDashboardService(dioClient: dioClient);

        return LeaveDashboardViewModel(service: leaveService)
          ..fetchAllLeaveData();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Row(
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back_ios, color: AppColors.black),
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => BottomNavigation()),
                    (route) => false, // Remove all previous routes
                  );
                },
              ),
              const Text(
                TextConstants.leaves,
                style: TextStyle(
                  color: AppColors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Tabs
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    _buildTabItem(
                      index: 0,
                      icon: Icons.dashboard,
                      label: 'Dashboard',
                    ),
                    SizedBox(width: 16.w),
                    _buildTabItem(
                      index: 1,
                      icon: Icons.edit_calendar_outlined,
                      label: 'Request Leave',
                    ),
                  ],
                ),
              ),

              // Screens
              Expanded(child: screens[selectedIndex]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final bool isSelected = selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => selectedIndex = index),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18.sp,
            color: isSelected ? Colors.blue : Colors.black54,
          ),
          SizedBox(width: 4.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              color: isSelected ? Colors.blue : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
