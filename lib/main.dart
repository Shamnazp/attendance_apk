import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Api_service/token_utils/token_expiry_handler.dart';
import 'package:ziya_attendence_app/Authentication/services/auth_service.dart';
import 'package:ziya_attendence_app/Authentication/view_models/otp_viewModel.dart';
import 'package:ziya_attendence_app/Holiday_list_screen/services/holiday_services.dart';
import 'package:ziya_attendence_app/Home_screen/Dashboard/dashboard_controller/dash_board_controller.dart';
import 'package:ziya_attendence_app/Leaves_screen/service/leave_request_service.dart';
import 'package:ziya_attendence_app/Leaves_screen/view_models/leave_dashboard_vm.dart';
import 'package:ziya_attendence_app/Check_in-out_section/services/qr_code_verification_service.dart';
import 'package:ziya_attendence_app/Attendance_screen/services/attendance_services.dart';
import 'package:ziya_attendence_app/Overview_section/services/overview_section_service.dart';
import 'package:ziya_attendence_app/Check_in-out_section/view_models/checkInOut_card_vm.dart';
import 'package:ziya_attendence_app/Notification/view_models/notification_vm.dart';
import 'package:ziya_attendence_app/Settings_screen/services/about_us_service.dart';
import 'package:ziya_attendence_app/Settings_screen/services/privacy_policy_service.dart';
import 'package:ziya_attendence_app/Settings_screen/services/terms_conditions_service.dart';
import 'package:ziya_attendence_app/leaves_screen/service/leave_dashboard_service.dart';
import 'Authentication/view_models/login_viewmodel.dart';
import 'Authentication/view_models/forgotPassword_ViewModel.dart';
import 'Authentication/view_models/resetPassword_viewModel.dart';
import 'Attendance_screen/view_models/attendance_vm.dart';
import 'Holiday_list_screen/view_models/holiday_view_model.dart';
import 'Check_in-out_section/view_models/face_verification_vm.dart';
import 'Check_in-out_section/view_models/qr_verification_viewmodel.dart';
import 'Leaves_screen/view_models/leave_request_viewmodel.dart';
import 'Overview_section/view_models/overview_section_vm.dart';
import 'Profile_screen/view_models/ProfileViewModel.dart';
import 'Authentication/views/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(
    MultiProvider(
      providers: [
        /// 1. LoginViewModel + DioClient + AuthService setup
        ChangeNotifierProvider<LoginViewModel>(
          create: (context) {
            final loginVM = LoginViewModel();
            final dioClient = DioClient(loginVM: loginVM);
            loginVM.updateDioClient(dioClient);
            return loginVM;
          },
        ),

        ProxyProvider<LoginViewModel, DioClient>(
          update: (_, loginVM, dioClient) {
            dioClient ??= DioClient(loginVM: loginVM);
            dioClient.updateLoginVM(loginVM);
            return dioClient;
          },
        ),

        ProxyProvider<DioClient, AuthService>(
          update: (_, dioClient, __) => AuthService(dioClient: dioClient),
        ),

        ChangeNotifierProxyProvider<DioClient, OtpViewModel>(
          create:
              (context) => OtpViewModel(dioClient: context.read<DioClient>()),
          update: (_, dioClient, vm) => OtpViewModel(dioClient: dioClient),
        ),

        /// 2. CheckInOutCardController (Correct, single instance)
        ChangeNotifierProxyProvider<LoginViewModel, CheckInOutCardController>(
          create: (context) {
            // Pass null context initially; controller will update context later
            return CheckInOutCardController(
              loginVM: context.read<LoginViewModel>(),
              context: null,
            );
          },
          update: (context, loginVM, controller) {
            controller ??= CheckInOutCardController(
              loginVM: loginVM,
              context: null,
            );

            controller.updateLoginVM(loginVM, context: context);
            controller.updateContext(context);

            return controller;
          },
        ),

        /// 3. QrVerificationViewModel
        ChangeNotifierProxyProvider2<
          CheckInOutCardController,
          DioClient,
          QrVerificationViewModel
        >(
          create: (context) {
            final checkInOut = context.read<CheckInOutCardController>();
            final dioClient = context.read<DioClient>();
            return QrVerificationViewModel(
              service: QrVerificationService(dio: dioClient.dio),
              checkInOutController: checkInOut,
            );
          },
          update: (_, checkInOut, dioClient, qrVM) {
            qrVM ??= QrVerificationViewModel(
              service: QrVerificationService(dio: dioClient.dio),
              checkInOutController: checkInOut,
            );
            return qrVM;
          },
        ),

        /// 4. Settings Services (T&C, About Us, Privacy Policy)
        Provider<TermsConditionsService>(
          create:
              (context) => TermsConditionsService(
                Provider.of<DioClient>(context, listen: false),
              ),
        ),
        Provider<AboutUsService>(
          create:
              (context) => AboutUsService(
                Provider.of<DioClient>(context, listen: false),
              ),
        ),
        Provider<PrivacyPolicyService>(
          create:
              (context) => PrivacyPolicyService(
                Provider.of<DioClient>(context, listen: false),
              ),
        ),

        /// 5. HolidayService
        ProxyProvider<LoginViewModel, HolidayService>(
          update: (_, loginVM, __) => HolidayService(loginVM: loginVM),
        ),

        /// 6. HolidayViewModel
        ChangeNotifierProxyProvider2<
          HolidayService,
          LoginViewModel,
          HolidayViewModel
        >(
          create:
              (context) => HolidayViewModel(
                apiService: context.read<HolidayService>(),
                token: context.read<LoginViewModel>().token ?? '',
              ),
          update: (_, holidayService, loginVM, vm) {
            vm ??= HolidayViewModel(
              apiService: holidayService,
              token: loginVM.token ?? '',
            );
            vm.updateToken(loginVM.token ?? '');
            return vm;
          },
        ),

        /// 7. AttendanceService
        ProxyProvider<DioClient, AttendanceService>(
          update: (_, dioClient, __) => AttendanceService(dioClient: dioClient),
        ),

        /// 8. AttendanceVM
        ChangeNotifierProxyProvider<AttendanceService, AttendanceVM>(
          create:
              (context) => AttendanceVM(
                attendanceService: context.read<AttendanceService>(),
              ),
          update: (_, service, vm) {
            vm ??= AttendanceVM(attendanceService: service);
            vm.attendanceService = service;
            return vm;
          },
        ),

        /// 9. Face Verification (ViewModel)
        ChangeNotifierProxyProvider3<
          LoginViewModel,
          CheckInOutCardController,
          DioClient,
          FaceVerificationViewModel
        >(
          create:
              (context) => FaceVerificationViewModel(
                loginVM: context.read<LoginViewModel>(),
                checkInOutController: context.read<CheckInOutCardController>(),
                dioClient: context.read<DioClient>(),
              ),
          update: (context, loginVM, checkInOut, dioClient, faceVM) {
            faceVM!.updateDependencies(
              loginVM: loginVM,
              checkInOutController: checkInOut,
              dioClient: dioClient,
            );
            return faceVM;
          },
        ),

        /// 10. NotificationViewModel
        ChangeNotifierProxyProvider<DioClient, NotificationViewModel>(
          create:
              (context) =>
                  NotificationViewModel(dioClient: context.read<DioClient>())
                    ..fetchNotifications(),
          update: (_, dioClient, notifVM) {
            notifVM ??= NotificationViewModel(dioClient: dioClient);
            notifVM.fetchNotifications();
            return notifVM;
          },
        ),

        /// 11. DashboardController
        ChangeNotifierProvider(create: (_) => DashboardController()),

        /// 12. LeaveDashboardViewModel
        ChangeNotifierProxyProvider<DioClient, LeaveDashboardViewModel>(
          create:
              (context) => LeaveDashboardViewModel(
                service: LeaveDashboardService(
                  dioClient: context.read<DioClient>(),
                ),
              ),
          update: (_, dioClient, vm) {
            vm ??= LeaveDashboardViewModel(
              service: LeaveDashboardService(dioClient: dioClient),
            );
            vm.fetchAllLeaveData();
            return vm;
          },
        ),

        /// 13. LeaveRequestViewModel
        ChangeNotifierProxyProvider<DioClient, LeaveRequestViewModel>(
          create: (context) {
            final dioClient = context.read<DioClient>();
            final service = LeaveRequestService(dioClient: dioClient);
            return LeaveRequestViewModel(service: service);
          },
          update: (context, dioClient, leaveVM) {
            leaveVM ??= LeaveRequestViewModel(
              service: LeaveRequestService(dioClient: dioClient),
            );
            return leaveVM;
          },
        ),

        /// 14. OverviewViewModel
        ChangeNotifierProxyProvider<DioClient, OverviewViewModel>(
          create: (context) {
            final dioClient = context.read<DioClient>();
            final overviewService = OverviewService(dioClient: dioClient);
            final viewModel = OverviewViewModel(
              overviewService: overviewService,
            );
            viewModel.fetchOverview();
            return viewModel;
          },
          update: (_, dioClient, vm) {
            vm ??= OverviewViewModel(
              overviewService: OverviewService(dioClient: dioClient),
            );
            vm.fetchOverview();
            return vm;
          },
        ),

        /// 15. ProfileViewModel
        ChangeNotifierProxyProvider<DioClient, ProfileViewModel>(
          create:
              (context) =>
                  ProfileViewModel(dioClient: context.read<DioClient>()),
          update: (_, dioClient, profileVM) {
            profileVM ??= ProfileViewModel(dioClient: dioClient);
            return profileVM;
          },
        ),

        /// 16. ResetPasswordViewModel
        ChangeNotifierProxyProvider<DioClient, ResetPasswordViewModel>(
          create:
              (context) =>
                  ResetPasswordViewModel(dioClient: context.read<DioClient>()),
          update:
              (_, dioClient, vm) =>
                  ResetPasswordViewModel(dioClient: dioClient),
        ),

        /// 17. ForgotPasswordViewModel
        ChangeNotifierProxyProvider<DioClient, ForgotPasswordViewModel>(
          create:
              (context) =>
                  ForgotPasswordViewModel(dioClient: context.read<DioClient>()),
          update:
              (_, dioClient, vm) =>
                  ForgotPasswordViewModel(dioClient: dioClient),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(393, 851),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          navigatorKey: AppNavigator.navigatorKey,
          debugShowCheckedModeBanner: false,
          home: const SplashScreen(),
        );
      },
    );
  }
}
