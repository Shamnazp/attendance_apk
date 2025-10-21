import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Authentication/view_models/login_viewmodel.dart';
import 'package:ziya_attendence_app/Common_widgets/status_card.dart';
import 'package:ziya_attendence_app/Holiday_list_screen/services/holiday_services.dart';
import 'package:ziya_attendence_app/Holiday_list_screen/view_models/holiday_view_model.dart';
import 'package:ziya_attendence_app/Home_screen/bottom_navigation/bottom_navigationBar.dart';
import '../../Constants/color_constants.dart';
import '../../Constants/text_constants.dart';
import '../widgets/holidayCalendar.dart';
import '../../Common_widgets/buildColorCode.dart';

class HolidayListScreen extends StatelessWidget {
  const HolidayListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loginVM = Provider.of<LoginViewModel>(context, listen: false);
    final token = loginVM.token ?? '';

    return ChangeNotifierProvider(
      create:
          (_) => HolidayViewModel(
            apiService: HolidayService(loginVM: loginVM),
            token: token,
          ),
      child: Consumer<HolidayViewModel>(
        builder: (context, vm, _) {
          if (vm.isLoading) {
            return const Scaffold(
              backgroundColor: AppColors.background,
              body: Center(child: CupertinoActivityIndicator()),
            );
          }

          return Scaffold(
            backgroundColor: AppColors.secondaryColor,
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
                        MaterialPageRoute(
                          builder: (context) => BottomNavigation(),
                        ),
                        (route) => false, // Remove all previous routes
                      );
                    },
                  ),
                  const Text(
                    TextConstants.holiday,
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
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 10.h,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// ✅ Replaced Row → GridView.count for responsive layout
                          GridView.count(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            crossAxisCount: 2,
                            mainAxisSpacing: 12.h,
                            crossAxisSpacing: 12.w,
                            childAspectRatio: 1.2,
                            children: [
                              StatusCard(
                                title: TextConstants.totalHolidays,
                                value: vm.totalHolidays.toString(),
                                subtitle: TextConstants.inAYear,
                                icon: Icons.calendar_month,
                                widget: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8.h),
                                  child: LinearPercentIndicator(
                                    percent: vm.totalHolidays / 30,
                                    backgroundColor:
                                        AppColors.progressTrackColor,
                                    progressColor: AppColors.progressColor,
                                    barRadius: Radius.circular(10.r),
                                    padding: EdgeInsets.zero,
                                    animation: true,
                                    animationDuration: 500,
                                  ),
                                ),
                              ),
                              StatusCard(
                                title: TextConstants.upcomingHolidays,
                                value: vm.upcomingHolidaysThisMonth.toString(),
                                subtitle: vm.remainingWorkingDaysThisMonth,
                                icon: Icons.calendar_month,
                                widget: SizedBox(height: 7.h),
                              ),
                            ],
                          ),

                          SizedBox(height: 20.h),

                          /// ✅ Color Codes
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: [
                                buildColorCode(
                                  AppColors.publicHclr,
                                  TextConstants.public,
                                ),
                                SizedBox(width: 10.w),
                                buildColorCode(
                                  AppColors.optionalHclr,
                                  TextConstants.optional,
                                ),
                                SizedBox(width: 10.w),
                                buildColorCode(
                                  AppColors.companyHclr,
                                  TextConstants.company,
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 10.h),

                          /// ✅ Calendar widget
                          HolidayCalendar(
                            dateColors: vm.getDateColors(),
                            holidays: vm.holidays, // pass actual holidays
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
