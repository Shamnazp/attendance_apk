import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:ziya_attendence_app/Check_in-out_section/models/punch_in_out_model.dart';
import 'package:ziya_attendence_app/constants/color_constants.dart';
import 'package:ziya_attendence_app/constants/text_constants.dart';

class PunchInOutSuccessScreen extends StatefulWidget {
  const PunchInOutSuccessScreen({
    super.key,
    required this.checkedIn,
    required this.record, // pass AttendanceRecord instead of String
  });

  final bool checkedIn;
  final AttendanceRecord record;

  @override
  State<PunchInOutSuccessScreen> createState() =>
      _PunchInOutSuccessScreenState();
}

class _PunchInOutSuccessScreenState extends State<PunchInOutSuccessScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // Animation setup
    _controller = AnimationController(
      duration: const Duration(seconds: 1), // fade-in duration
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _controller.forward();

    // Automatically close screen after a short duration
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(
        const Duration(milliseconds: 1800),
      ); // <-- wait 2 seconds
      if (!mounted) return;
      Navigator.pop(context, true); // close screen
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Format time from AttendanceRecord (inTime/outTime)
  String _formatTime(AttendanceRecord record) {
    try {
      DateTime? dt = widget.checkedIn ? record.inTime : record.outTime;

      if (dt == null) return "--:--";

      return DateFormat('hh:mm a').format(dt.toLocal());
    } catch (_) {
      return "--:--";
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color statusColor =
        widget.checkedIn ? AppColors.successGreen : AppColors.successOrange;
    final String statusText =
        widget.checkedIn
            ? TextConstants.punchInSuccessFull
            : TextConstants.punchOutSuccessFull;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.white, statusColor.withOpacity(0.8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            SizedBox(height: 200.h),
            Center(
              child: FadeTransition(
                opacity: _animation,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 40.r,
                      backgroundColor: statusColor,
                      child: Image.asset(
                        TextConstants.checkIcon,
                        width: 40.sp,
                        height: 40.sp,
                        color: Colors.white,
                        fit: BoxFit.contain,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      "$statusText at\n${_formatTime(widget.record)}",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
