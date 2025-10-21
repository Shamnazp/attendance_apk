import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Check_in-out_section/views/punch_in_out_success_screen.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../view_models/checkInOut_card_vm.dart';
import '../view_models/face_verification_vm.dart';

class FaceVerificationScreen extends StatefulWidget {
  final bool isCheckIn;
  const FaceVerificationScreen({super.key, required this.isCheckIn});

  @override
  State<FaceVerificationScreen> createState() => _FaceVerificationScreenState();
}

class _FaceVerificationScreenState extends State<FaceVerificationScreen>
    with WidgetsBindingObserver {
  late FaceVerificationViewModel viewModel;
  bool _initFailed = false;
  bool _isDisposing = false;
  bool _isCapturingLocally = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _initCamera());
  }

  Future<void> _initCamera() async {
    if (!mounted || _isDisposing) return;
    viewModel = Provider.of<FaceVerificationViewModel>(context, listen: false);
    try {
      await viewModel.initCameraSafe(front: true);
      if (!mounted || _isDisposing) return;
      setState(() => _initFailed = false);
    } catch (_) {
      if (!mounted || _isDisposing) return;
      setState(() => _initFailed = true);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (!mounted || _isDisposing) return;
    if (viewModel.isDisposed) return;

    final controller = viewModel.cameraController;
    if (controller == null || !controller.value.isInitialized) return;

    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      await controller.dispose();
      if (!mounted || _isDisposing) return;
      viewModel.cameraController = null;
    } else if (state == AppLifecycleState.resumed) {
      await Future.delayed(const Duration(milliseconds: 300));
      if (!mounted || _isDisposing) return;
      await viewModel.initCameraSafe(front: viewModel.selectedCameraIndex == 0);
    }
  }

  @override
  void dispose() {
    _isDisposing = true;
    WidgetsBinding.instance.removeObserver(this);
    viewModel.disposeCamera();
    super.dispose();
  }

  Future<void> _captureAndVerify() async {
    if (viewModel.isLoading || !mounted || _isDisposing || _isCapturingLocally)
      return;

    setState(() => _isCapturingLocally = true);

    final image = await viewModel.captureImage();
    if (image == null || !mounted || _isDisposing) {
      if (mounted) setState(() => _isCapturingLocally = false);
      return;
    }

    final result = await viewModel.punchWithFace(image, widget.isCheckIn);
    if (!mounted || _isDisposing) return;

    if (result.success) {
      final checkInOutController = Provider.of<CheckInOutCardController>(
        context,
        listen: false,
      );
      await checkInOutController.loadAttendance();
      if (!mounted || _isDisposing) return;

      final todayRecord = checkInOutController.todayRecord;
      if (todayRecord != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder:
                (_) => PunchInOutSuccessScreen(
                  checkedIn: widget.isCheckIn,
                  record: todayRecord,
                ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(TextConstants.punchPartial),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message ?? TextConstants.punchFail)),
      );
    }

    if (mounted) setState(() => _isCapturingLocally = false);
  }

  @override
  Widget build(BuildContext context) {
    viewModel = Provider.of<FaceVerificationViewModel>(context);

    if (_initFailed) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Text(
            TextConstants.cameraInitFailed,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.red, fontSize: 16.sp),
          ),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          Container(
            constraints: const BoxConstraints.expand(),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.gradientStart,
                  AppColors.gradientMiddle,
                  AppColors.gradientEnd,
                ],
                stops: [0.5, 0.8, 1.0],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 60.h),
                    Padding(
                      padding: EdgeInsets.only(
                        top: 30.h,
                        bottom: 40.h,
                        left: 30.w,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            TextConstants.faceVerificationTitle,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 32.sp,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            TextConstants.faceVerificationSubtitle,
                            style: TextStyle(
                              color: Colors.black.withOpacity(0.8),
                              fontSize: 17.sp,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 40.h),
                    Center(
                      child: Container(
                        width: 260.w,
                        height: 320.h,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child:
                            viewModel.cameraController == null ||
                                    !viewModel
                                        .cameraController!
                                        .value
                                        .isInitialized
                                ? Center(child: CircularProgressIndicator())
                                : ClipRRect(
                                  borderRadius: BorderRadius.circular(12.r),
                                  child: LayoutBuilder(
                                    builder: (context, constraints) {
                                      final rawScale =
                                          constraints.maxWidth /
                                          constraints.maxHeight *
                                          viewModel
                                              .cameraController!
                                              .value
                                              .aspectRatio;
                                      final adjustedScale = rawScale * 0.999;

                                      return Transform.scale(
                                        scale: adjustedScale,
                                        child: Center(
                                          child: CameraPreview(
                                            viewModel.cameraController!,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 40.h, bottom: 50.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 26.r,
                            backgroundColor: AppColors.iconBackground,
                            child: IconButton(
                              icon: Icon(
                                Icons.cameraswitch,
                                color: AppColors.iconColor,
                                size: 26.sp,
                              ),
                              onPressed:
                                  viewModel.isLoading || _isCapturingLocally
                                      ? null
                                      : viewModel.switchCamera,
                              splashRadius: 26.sp,
                            ),
                          ),
                          SizedBox(width: 30.w),
                          GestureDetector(
                            onTap:
                                viewModel.isLoading || _isCapturingLocally
                                    ? null
                                    : _captureAndVerify,
                            child: CircleAvatar(
                              radius: 42.r,
                              backgroundColor: AppColors.progressIndicator,
                              child: Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 52.sp,
                              ),
                            ),
                          ),
                          SizedBox(width: 30.w),
                          CircleAvatar(
                            radius: 26.r,
                            backgroundColor: AppColors.iconBackground,
                            child: IconButton(
                              icon: Icon(
                                viewModel.isFlashOn
                                    ? Icons.flash_on
                                    : Icons.flash_off,
                                color: AppColors.iconColor,
                                size: 26.sp,
                              ),
                              onPressed:
                                  viewModel.isLoading ||
                                          _isCapturingLocally ||
                                          !viewModel.isFlashSupported
                                      ? null
                                      : viewModel.toggleFlash,
                              splashRadius: 26.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (viewModel.isLoading || _isCapturingLocally)
            Container(
              color: Colors.black38,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      color: AppColors.progressIndicator,
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      TextConstants.verifying,
                      style: TextStyle(
                        color: AppColors.verifyingText,
                        fontSize: 18.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
