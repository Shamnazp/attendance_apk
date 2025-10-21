import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ziya_attendence_app/Check_in-out_section/views/punch_in_out_success_screen.dart';
import 'package:ziya_attendence_app/Check_in-out_section/view_models/checkInOut_card_vm.dart';
import 'package:ziya_attendence_app/Check_in-out_section/view_models/qr_verification_viewmodel.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';

class QrVerificationScreen extends StatefulWidget {
  final bool isCheckIn;
  const QrVerificationScreen({super.key, required this.isCheckIn});

  @override
  State<QrVerificationScreen> createState() => _QrVerificationScreenState();
}

class _QrVerificationScreenState extends State<QrVerificationScreen> {
  late MobileScannerController _scannerController;
  String? _scannedCode;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController(
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _captureAndVerify(
    BuildContext context,
    QrVerificationViewModel viewModel,
    CheckInOutCardController checkController,
  ) async {
    if (_scannedCode == null || _isProcessing) return;

    setState(() => _isProcessing = true);

    final currentLocation = await checkController.getLocation();
    final latitude = checkController.latitude;
    final longitude = checkController.longitude;

    final success =
        widget.isCheckIn
            ? await viewModel.punchIn(
              qrCode: _scannedCode!,
              latitude: latitude,
              longitude: longitude,
            )
            : await viewModel.punchOut(
              qrCode: _scannedCode!,
              latitude: latitude,
              longitude: longitude,
            );

    if (!mounted) return;

    if (success) {
      await checkController.loadAttendance();
      final record = checkController.todayRecord;

      if (record != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder:
                (_) => PunchInOutSuccessScreen(
                  checkedIn: widget.isCheckIn,
                  record: record,
                ),
          ),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(TextConstants.punchPartial)));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            viewModel.errorMessage ??
                viewModel.lastResponse?["message"] ??
                TextConstants.qrError,
          ),
        ),
      );
    }

    setState(() => _isProcessing = false);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<QrVerificationViewModel>(context);
    final checkController = Provider.of<CheckInOutCardController>(context);

    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 50.h),
                  Padding(
                    padding: EdgeInsets.only(
                      top: 50.h,
                      bottom: 30.h,
                      left: 30.w,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          TextConstants.qrVerificationTitle,
                          style: TextStyle(
                            fontSize: 32.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          TextConstants.qrVerificationSubtitle,
                          style: TextStyle(
                            fontSize: 18.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 40.h),

                  // Camera / Scan area
                  Center(
                    child: Container(
                      width: 260.w,
                      height: 320.h,
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(12.r),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.cardShadow,
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child: MobileScanner(
                          controller: _scannerController,
                          onDetect: (capture) {
                            if (_scannedCode != null) return;
                            final code = capture.barcodes.first.rawValue;
                            if (code != null && code.isNotEmpty) {
                              setState(() => _scannedCode = code);
                            }
                          },
                        ),
                      ),
                    ),
                  ),

                  // Bottom Gradient and Button
                  Container(
                    width: double.infinity,
                    height: 250.h,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.gradientStart,
                          AppColors.gradientEnd,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 50.w,
                        vertical: 30.h,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_scannedCode != null)
                            Text(
                              "${TextConstants.scannedLabel} $_scannedCode",
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppColors.textSecondary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          SizedBox(height: 10.h),
                          SizedBox(
                            width: double.infinity,
                            height: 50.h,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.buttonColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                              ),
                              onPressed:
                                  (viewModel.isLoading || _isProcessing)
                                      ? null
                                      : () => _captureAndVerify(
                                        context,
                                        viewModel,
                                        checkController,
                                      ),
                              child: Text(
                                viewModel.isLoading || _isProcessing
                                    ? TextConstants.processing
                                    : TextConstants.verifyQR,
                                style: TextStyle(
                                  color: AppColors.textOnButton,
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Overlay loader while processing
            if (viewModel.isLoading || _isProcessing)
              Container(
                color: AppColors.overlay,
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.qrProgressIndicator,
                    strokeWidth: 3.h,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
