import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Authentication/view_models/login_viewmodel.dart';
import 'package:ziya_attendence_app/Authentication/views/login_screen.dart';
import 'package:ziya_attendence_app/Constants/api_endpoints.dart';
import 'package:ziya_attendence_app/Constants/color_constants.dart';
import 'package:ziya_attendence_app/Constants/text_constants.dart';
import 'package:ziya_attendence_app/Home_screen/bottom_navigation/bottom_navigationBar.dart';
import 'package:dio/dio.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  late LoginViewModel _loginVM;
  late DioClient _dioClient;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: TextConstants.splashFade,
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _controller.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initApp();
    });
  }

  Future<void> _initApp() async {
    // ✅ Use provider to ensure singleton LoginViewModel
    _loginVM = Provider.of<LoginViewModel>(context, listen: false);
    _dioClient = DioClient(loginVM: _loginVM);

    await Future.delayed(const Duration(seconds: 2)); // splash fade

    // Load credentials and try to get valid token
    await _loginVM.loadSavedCredentials();

    final token = await _loginVM.getValidAccessToken(forceSilent: true);

    if (token == null || token.isEmpty) {
      _goToLogin();
      return;
    }

    try {
      // Call backend to verify token
      final response = await _dioClient.dio.get(
        ApiEndpoints.checkLogin,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      if (response.statusCode == 200 && response.data["success"] == true) {
        _goToHome();
      } else {
        _goToLogin();
      }
    } on DioError catch (e) {
      debugPrint("Splash API error: ${e.message}");
      _goToLogin();
    } catch (e) {
      debugPrint("Splash error: $e");
      _goToLogin();
    }
  }

  void _goToHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const BottomNavigation()),
    );
  }

  void _goToLogin() {
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginPage()));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            FadeTransition(
              opacity: _fadeAnimation,
              child: Image.asset(
                TextConstants.logoBackground,
                width: 120.w,
                height: 120.w,
                fit: BoxFit.contain,
              ),
            ),
            Image.asset(
              TextConstants.logoText,
              width: 180.w,
              height: 180.w,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }
}
