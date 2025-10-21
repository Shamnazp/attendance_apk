import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Authentication/view_models/login_viewmodel.dart';
import 'package:ziya_attendence_app/Constants/color_constants.dart';
import 'package:ziya_attendence_app/Constants/text_constants.dart';
import 'package:ziya_attendence_app/Constants/validator.dart';
import 'package:ziya_attendence_app/Authentication/views/account_verified_screen.dart';
import 'package:ziya_attendence_app/Authentication/views/buffering_screen.dart';
import 'package:ziya_attendence_app/Authentication/views/forgot_pass_screen.dart';
import 'package:ziya_attendence_app/Authentication/widgets/customTextfield.dart';
import 'package:ziya_attendence_app/Authentication/widgets/login_title_widget.dart';
import 'package:ziya_attendence_app/Authentication/widgets/logo_widget.dart';
import 'package:ziya_attendence_app/Authentication/widgets/remember_me_widget.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLocked = false; // ✅ Prevent multiple taps

  Future<void> _handleLogin(BuildContext context) async {
    if (_isLocked) return; // ✅ Block if already tapped
    final vm = Provider.of<LoginViewModel>(context, listen: false);

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLocked = true);
    vm.toggleLoading(true);

    // ✅ Show buffering overlay before async begins
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;
    overlayEntry = OverlayEntry(builder: (_) => const BufferingScreen());
    overlay?.insert(overlayEntry);

    try {
      final result = await vm.login();

      overlayEntry.remove();

      if (!mounted) return;

      if (result[TextConstants.success] == true) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AccountVerifiedScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result[TextConstants.message] ?? TextConstants.loginFailed,
            ),
          ),
        );
      }
    } catch (e) {
      overlayEntry.remove();
    } finally {
      vm.toggleLoading(false);
      // ✅ Unlock after a small safe delay to prevent spam
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) setState(() => _isLocked = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<LoginViewModel>(context);
    final isLandscape = 1.sw > 1.sh;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 20.h),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isLandscape ? 0.6.sw : 500.w),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const LogoWidget(),
                  SizedBox(height: 30.h),
                  const LoginTitle(),
                  SizedBox(height: 30.h),

                  CustomTextField(
                    label: TextConstants.email,
                    hint: TextConstants.enterEmail,
                    icon: Icons.email,
                    controller: vm.emailCtrl,
                    validator: Validator.email,
                  ),
                  SizedBox(height: 18.h),

                  CustomTextField(
                    label: TextConstants.password,
                    hint: TextConstants.enterPassword,
                    icon: Icons.lock,
                    controller: vm.passCtrl,
                    isPassword: true,
                    obscureText: vm.obscurePassword,
                    togglePassword: vm.togglePasswordVisibility,
                    validator: Validator.password,
                  ),
                  SizedBox(height: 10.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RememberMeRow(vm: vm),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ForgotPasswordView(),
                            ),
                          );
                        },
                        child: const Text(
                          TextConstants.forgotPassword,
                          style: TextStyle(
                            fontSize: 15,
                            color: AppColors.blue,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 30.h),

                  SizedBox(
                    width: double.infinity,
                    height: 45.h,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.buttonColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5.r),
                        ),
                      ),
                      // ✅ Prevent taps when locked or loading
                      onPressed:
                          (vm.isLoading || _isLocked)
                              ? null
                              : () => _handleLogin(context),
                      child:
                          vm.isLoading
                              ? SizedBox(
                                height: 22.w,
                                width: 22.w,
                                child: const CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation(
                                    AppColors.white,
                                  ),
                                  strokeWidth: 2,
                                ),
                              )
                              : Text(
                                TextConstants.login,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                    ),
                  ),
                  SizedBox(height: 40.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
