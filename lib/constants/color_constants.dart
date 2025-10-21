import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';

class AppColors {
  ////////////////////////////////////////
  static const Color gradientStart = Colors.white;
  static const Color gradientMiddle = Color(0xFFBDE5FA);
  static const Color gradientEnd = Color(0xFF4BB5F6);
  static const Color containerShadow = Colors.black12;
  static const Color progressIndicator = Color(
    0xFF4BB5F6,
  ); // or your buttonColor
  static const Color iconColor = Colors.black;
  static const Color iconBackground = Colors.white;
  static const Color verifyingText = Colors.white;
  static const Color errorText = Colors.red;
  static const Color greyText = Color(0xFFA8A8A8);
  static const Color screenBackground = Colors.white;
  static const Color textPrimary = Colors.black;
  static const Color textSecondary = Colors.black54;
  static const Color cardBackground = Color(0xFFF5F5F5);
  static const Color cardShadow = Colors.black12;
  static const Color textOnButton = Colors.white;
  static const Color overlay = Colors.black45;
  static const Color qrProgressIndicator = Colors.white;
  static const Color unselectedIcon = Colors.grey;
  static const Color greyIcon = Color.fromARGB(255, 165, 158, 158);
  static const Color snackBarBg = Color(0xFF2C2C2E);
  static const Color black87 = Colors.black87;
  static const Color notTaken = Color.fromARGB(255, 84, 86, 87);
  static const Color errorColor = Colors.redAccent;
  static const Color primaryBlue = Color(0xFF004E8C);
  static const Color black26 = Colors.black26;
  static const Color tableHeaderBlue = Color(0xFF00A0E3);
  static const Color tableBodyText = Color(0xFF374151);
  static const Color tableBorder = Color(0xFFE5E5E5);
  static const Color white = Colors.white;
  /////////////////////////////////
  static const Color customGreen = Color(0xFF94C21A);
  static const Color loadingCir = Color.fromRGBO(187, 222, 251, 0.3);
  static const Color leaveFieldBlack = Color(0xFF909090);
  static const Color leavesTextBlack = Color(0xFF4D4D4D);
  static const Color buttonColor = Colors.blue;
  static const Color primaryColor = Colors.black;
  static const Color secondaryColor = Colors.white;
  static Color secondaryButton = Colors.grey[300]!;
  static const selectedTextColor = Colors.white;
  static const unSelectedTextColor = Colors.black87;
  static const lightText = Color.fromARGB(255, 39, 39, 39);
  static const background = Colors.white;
  static const Color dashboardAttendanceColor = Colors.green;
  static const Color dashboardLeavesColor = Colors.orange;
  static const Color checkOutTextClr = Color.fromARGB(255, 255, 174, 0);
  static const Color dashboardLeavesStatusColor = Colors.purple;
  static const Color dashboardHolidayColor = Colors.blue;
  static const Color dashboardPayslipColor = Colors.teal;
  static const Color dashboardGridItemColor = Colors.teal;
  static const Color dashboardGridTextColor = Colors.black;
  static const Color dashboardReportsColor = Colors.redAccent;
  static const Color listHeadingsTextColor = Colors.green;
  static const Color leaveScreenTextColor = Colors.black45;
  static const Color listDescriptionTextColor = Colors.black87;
  static const Color successGreen = Color(0xff51f21f);
  static const Color successOrange = Color(0xfff27e1f);
  static const Color presenceClr = Colors.green;
  static const Color absenceClr = Colors.red;
  static const Color leavesClr = Colors.orangeAccent;
  static const Color lateClr = Colors.blue;
  static const Color leavesOverviewContClr = Colors.blue;
  static const Color leavesOverviewIconClr = Colors.blue;
  static Color warningClr = Colors.brown[600]!;
  static const Color tagOfficeText = Colors.blue;
  static const Color tagOfficeBg = Color(0xFFD0E8FF);
  static const Color tagQrBg = Color(0xFFFFE0B2);
  static const Color tagQrText = Colors.orange;
  static const Color tagSelfieText = Colors.orange;
  static const Color tagSelfieBg = Color(0xFFFFE0B2);
  static const Color calendarBorder = Color(0xFFDADADA);
  static const Color calendarWeekday = Colors.blue;
  static const Color calendarWeekend = Colors.red;
  static const Color tagBorderClr = Colors.blue;
  static const Color publicClr = Color(0xFF4CAF50);
  static const Color optionalClr = Color(0xFFFFC107);
  static const Color halfDayClr = Color(0xFFFFC107);
  static const Color avgHrsClr = Color(0xFF2196F3);
  static const Color companyClr = Color(0xFF2196F3);

  static const Color progressTrackColor = Color(0xFFB3E5FC);
  static const Color progressColor = Colors.blue;
  static const Color greyBorder = Color(0xFFE0E0E0);
  static const Color approved = Colors.green;
  static const Color rejected = Colors.red;
  static Color pending = Colors.yellow.shade600;
  static const netPayBackground = Color(0xFFD0F0C0);
  static const netPayAccent = Colors.green;
  //payslip screen
  static const Color black = Colors.black;
  static const Color black54 = Colors.black54;
  static const Color red = Colors.red;
  static const Color orange = Colors.orange;
  static const Color blue = Colors.blue;
  static const Color green = Colors.green;
  static const Color grey = Colors.grey;
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey200 = Color(0xFFEEEEEE);
  static const Color grey300 = Color(0xFFE0E0E0);
  static const Color blue50 = Color(0xFFE3F2FD);
  static const Color greenLight = Color(0xFFC8E6C9);
  static const payslipTitle = PdfColors.blue;
  static const payslipSubtitle = PdfColors.green;
  static const payslipLightGreen = PdfColors.lightGreen100;
  static const payslipDivider = PdfColors.grey300;
  static const payslipSectionBg = PdfColors.grey200;
  static const payslipHighlight = PdfColors.lightBlue100;
  static const payslipNetPayBg = PdfColors.green100;
  static const generatedTextColor = Colors.green;
  static const downloadTextColor = Colors.blue;
  // profile screen
  static const Color textGrey = Color(0xFF888888);
  static const Color whiteColor = Color(0xFFFFFFFF);
  static const Color gradientBlue = CupertinoColors.activeBlue;
  static const Color gradientGreen = Colors.green;
  //notification screen
  static const errorRed = Color(0xFFE53935);
  static const warningOrange = Color(0xFFF57C00);
  static const summaryBlue = Color(0xFF3F51B5);
  static const shiftBlue = Color(0xFF2196F3);

  //otpscreen
  static const Color otpTitleClr = Color(0xFF000000);
  static const Color otpSubtitleClr = Color(0xFF757575);
  static const Color otpButtonClr = Color(0xFF1976D2);
  static const Color otpErrorClr = Color(0xFFD32F2F);
  static const Color otpBackgroundClr = Color(0xFFFFFFFF);
  // Reset Password Screen
  static const Color resetBackgroundClr = Color(0xFFF5F5F5);
  static const Color resetTitleClr = Color(0xFF000000);
  static const Color resetSubtitleClr = Color(0xFF757575);
  static const Color resetCardClr = Color(0xFFFFFFFF);
  static const Color resetCancelBtnClr = Color(0xFF9E9E9E);
  static const Color resetButtonClr = Color(0xFF1976D2);
  static const Color resetErrorClr = Color(0xFFD32F2F);
  static const Color resetSuccessClr = Color(0xFF2E7D32);
  static const Color acVerifiedClr = Color.fromARGB(255, 56, 142, 228);
  static const Color acVerifiedMsgClr = Color.fromARGB(255, 62, 189, 68);
  //Buffering screen
  static const loaderRingClr = Color(0xFF0A73FF);
  // Holiday screen
  static const Color publicHclr = Colors.green;
  static const Color optionalHclr = Colors.orangeAccent;
  static const Color companyHclr = Color.fromARGB(255, 134, 207, 255);
  // check in-out card

  static const Color checkInCardBackground = Color(
    0xFFEBF5FF,
  ); // light blue shade
  static const Color checkOutClr = Color(0xFFE74C3C);
  static const Color loadingOverlay = Color(
    0x88000000,
  ); // semi-transparent black
  static const Color locationIcon = Colors.red;
}
