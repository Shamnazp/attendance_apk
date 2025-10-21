import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Authentication/view_models/login_viewmodel.dart';
import 'package:ziya_attendence_app/Leaves_screen/service/leave_request_service.dart';
import 'package:ziya_attendence_app/Leaves_screen/view_models/leave_request_viewmodel.dart';
import 'package:ziya_attendence_app/Leaves_screen/widgets/attachment_field.dart';
import 'package:ziya_attendence_app/Leaves_screen/widgets/label_widget.dart';
import 'package:ziya_attendence_app/Leaves_screen/widgets/leave_date_picker.dart';
import 'package:ziya_attendence_app/Leaves_screen/widgets/leave_type_picker.dart';
import 'package:ziya_attendence_app/Leaves_screen/widgets/read_only_field.dart';
import 'package:ziya_attendence_app/Leaves_screen/widgets/text_area_widget.dart';
import 'package:ziya_attendence_app/Profile_screen/view_models/ProfileViewModel.dart';
import 'package:ziya_attendence_app/constants/color_constants.dart';

class LeavesRequestScreen extends StatefulWidget {
  const LeavesRequestScreen({super.key});

  @override
  State<LeavesRequestScreen> createState() => _LeavesRequestScreenState();
}

class _LeavesRequestScreenState extends State<LeavesRequestScreen> {
  final TextEditingController _reasonController = TextEditingController();
  DateTime? _fromDate;
  DateTime? _toDate;
  String _leaveType = '';
  File? _pickedFile;
  String? _attachedFileName;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isLoaded) {
        Provider.of<ProfileViewModel>(context, listen: false).loadProfile();
        _isLoaded = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileVM = Provider.of<ProfileViewModel>(context);
    Provider.of<LoginViewModel>(context, listen: false);
    final dioClient = Provider.of<DioClient>(context, listen: false);
    return ChangeNotifierProvider<LeaveRequestViewModel>(
      create:
          (_) => LeaveRequestViewModel(
            service: LeaveRequestService(dioClient: dioClient),
          ),
      child: Consumer<LeaveRequestViewModel>(
        builder: (context, leaveVM, child) {
          final profile = profileVM.profile;
          final employeeName = profile?.name ?? "-";
          final employeeId = profile?.employeeId ?? "-";

          return Scaffold(
            backgroundColor: AppColors.white,
            body: SafeArea(
              child:
                  profileVM.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : profileVM.error != null
                      ? Center(child: Text("Error: ${profileVM.error}"))
                      : profile == null
                      ? const Center(child: Text("No profile data"))
                      : SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 16.h,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              child: Text(
                                "Apply for Leave",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryColor,
                                  fontSize: 24.sp,
                                ),
                              ),
                            ),
                            LabelWidget(text: "Employee Name"),
                            ReadOnlyField(
                              value: employeeName,
                              icon: Icons.perm_identity,
                            ),
                            LabelWidget(text: "Employee ID"),
                            ReadOnlyField(
                              value: employeeId,
                              icon: Icons.badge_outlined,
                            ),
                            SizedBox(height: 16.h),
                            Row(
                              children: [
                                Expanded(child: LabelWidget(text: "From")),
                                SizedBox(width: 40.w),
                                Expanded(child: LabelWidget(text: "To")),
                              ],
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: LeaveFormDatePicker(
                                    hint: "From Date",
                                    selectedDate: _fromDate,
                                    onDatePicked:
                                        (date) => setState(() {
                                          _fromDate = date;
                                          _toDate = null;
                                        }),
                                    isFromDate: true,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 6.w,
                                  ),
                                  child: Icon(
                                    (_fromDate == null)
                                        ? Icons.switch_right
                                        : (_toDate == null)
                                        ? Icons.switch_left
                                        : Icons.switch_right,
                                    size: 22.sp,
                                    color: AppColors.leavesTextBlack,
                                  ),
                                ),
                                Expanded(
                                  child: LeaveFormDatePicker(
                                    hint: "To Date",
                                    selectedDate: _toDate,
                                    onDatePicked:
                                        (date) =>
                                            setState(() => _toDate = date),
                                    isFromDate: false,
                                    fromDate: _fromDate,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 20.h),
                            LabelWidget(text: "Leave Type"),
                            LeaveTypePicker(
                              selectedType: _leaveType,
                              onSelected:
                                  (type) => setState(() => _leaveType = type),
                            ),
                            LabelWidget(text: "Reason"),
                            TextAreaWidget(controller: _reasonController),
                            LabelWidget(text: "Attachment"),
                            AttachmentField(
                              fileName: _attachedFileName,
                              onFilePicked:
                                  (file) => setState(() {
                                    _pickedFile = file;
                                    _attachedFileName =
                                        file.path.split("/").last;
                                  }),
                            ),
                            SizedBox(height: 30.h),
                            SizedBox(
                              width: double.infinity,
                              height: 55.h,
                              child: ElevatedButton(
                                onPressed:
                                    leaveVM.isSubmitting
                                        ? null
                                        : () => _submit(context, leaveVM),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.buttonColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5.r),
                                  ),
                                  elevation: 0,
                                ),
                                child:
                                    leaveVM.isSubmitting
                                        ? const CircularProgressIndicator(
                                          color: Colors.white,
                                        )
                                        : Text(
                                          "Submit",
                                          style: TextStyle(
                                            color: AppColors.selectedTextColor,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16.sp,
                                          ),
                                        ),
                              ),
                            ),
                          ],
                        ),
                      ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _submit(
    BuildContext context,
    LeaveRequestViewModel leaveVM,
  ) async {
    if (_fromDate == null ||
        _toDate == null ||
        _leaveType.isEmpty ||
        _reasonController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    leaveVM.fromDate = _fromDate;
    leaveVM.toDate = _toDate;
    leaveVM.leaveType = _leaveType;
    leaveVM.attachment = _pickedFile;

    final success = await leaveVM.submitLeave(
      reason: _reasonController.text.trim(),
    );

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Leave applied successfully ✅")),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: ${leaveVM.error}")));
    }
  }
}
