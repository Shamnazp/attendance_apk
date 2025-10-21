import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';

import 'package:ziya_attendence_app/Leaves_screen/view_models/leave_request_viewmodel.dart';
import 'package:ziya_attendence_app/Profile_screen/models/profile_model.dart';
import 'package:ziya_attendence_app/constants/color_constants.dart';
import 'package:ziya_attendence_app/constants/text_constants.dart';

class LeaveFormStateless extends StatelessWidget {
  final ProfileModel profile;

  const LeaveFormStateless({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final leaveVM = Provider.of<LeaveRequestViewModel>(context);
    final TextEditingController reasonController = TextEditingController();

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            TextConstants.applyForLeave,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.primaryColor,
              fontSize: 24.sp,
            ),
          ),
          SizedBox(height: 16.h),
          _buildLabel(TextConstants.employeeName),
          _buildReadOnlyField(
            profile.name ?? TextConstants.emptyPlaceholder,
            Icons.perm_identity,
          ),
          _buildLabel(TextConstants.employeeId),
          _buildReadOnlyField(
            profile.employeeId ?? TextConstants.emptyPlaceholder,
            Icons.badge_outlined,
          ),
          SizedBox(height: 16.h),
          _buildLabel(TextConstants.fromDate),
          _buildDatePickerField(context, leaveVM.fromDate, leaveVM.setFromDate),
          SizedBox(height: 12.h),
          _buildLabel(TextConstants.toDate),
          _buildDatePickerField(context, leaveVM.toDate, leaveVM.setToDate),
          SizedBox(height: 12.h),
          _buildLabel(TextConstants.leaveType),
          _buildLeaveTypePicker(
            context,
            leaveVM.leaveType,
            leaveVM.setLeaveType,
          ),
          SizedBox(height: 12.h),
          _buildLabel(TextConstants.reason),
          _buildTextArea(reasonController),
          SizedBox(height: 12.h),
          _buildLabel(TextConstants.attachment),
          _buildAttachmentField(
            context,
            leaveVM.attachment,
            leaveVM.setAttachment,
          ),
          SizedBox(height: 20.h),
          SizedBox(
            width: double.infinity,
            height: 55.h,
            child: ElevatedButton(
              onPressed:
                  leaveVM.isSubmitting
                      ? null
                      : () async {
                        final success = await leaveVM.submitLeave(
                          reason: reasonController.text,
                        );
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(TextConstants.leaveSuccessMessage),
                            ),
                          );
                          Navigator.pop(context);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${TextConstants.errorPrefix}${leaveVM.error}',
                              ),
                            ),
                          );
                        }
                      },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5.r),
                ),
              ),
              child:
                  leaveVM.isSubmitting
                      ? const CircularProgressIndicator(color: AppColors.white)
                      : Text(
                        TextConstants.submit,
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
    );
  }

  Widget _buildLabel(String text) => Padding(
    padding: EdgeInsets.only(top: 10.h, bottom: 6.h),
    child: Text(
      text,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        color: AppColors.leavesTextBlack,
        fontSize: 15.sp,
      ),
    ),
  );

  Widget _buildReadOnlyField(String value, IconData icon) => Card(
    color: AppColors.whiteColor,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.r)),
    child: Container(
      height: 50.h,
      alignment: Alignment.centerLeft,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: Row(
        children: [
          Icon(icon, size: 18.sp, color: AppColors.leaveFieldBlack),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: AppColors.leaveFieldBlack,
                fontSize: 14.sp,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildTextArea(TextEditingController controller) => Card(
    color: AppColors.whiteColor,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.r)),
    child: Container(
      height: 120.h,
      padding: EdgeInsets.all(12.w),
      child: TextField(
        controller: controller,
        maxLines: null,
        expands: true,
        decoration: const InputDecoration(
          hintText: TextConstants.enterReason,
          border: InputBorder.none,
        ),
        style: TextStyle(color: AppColors.leaveFieldBlack, fontSize: 14.sp),
      ),
    ),
  );

  Widget _buildDatePickerField(
    BuildContext context,
    DateTime? date,
    Function(DateTime) onSelected,
  ) {
    return Card(
      child: InkWell(
        onTap: () async {
          final now = DateTime.now();
          final picked = await showDatePicker(
            context: context,
            initialDate: date ?? now,
            firstDate: now,
            lastDate: DateTime(2027),
          );
          if (picked != null) onSelected(picked);
        },
        child: Container(
          height: 50.h,
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Text(
            date == null
                ? TextConstants.selectDate
                : DateFormat("MMM-d").format(date),
          ),
        ),
      ),
    );
  }

  Widget _buildLeaveTypePicker(
    BuildContext context,
    String type,
    Function(String) onSelected,
  ) {
    return Card(
      child: InkWell(
        onTap: () {
          final leaveTypes = TextConstants.leaveTypes;
          showDialog(
            context: context,
            builder:
                (_) => Dialog(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children:
                        leaveTypes
                            .map(
                              (t) => ListTile(
                                title: Text(t),
                                onTap: () {
                                  onSelected(t);
                                  Navigator.pop(context);
                                },
                              ),
                            )
                            .toList(),
                  ),
                ),
          );
        },
        child: Container(
          height: 50.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          alignment: Alignment.centerLeft,
          child: Text(type.isEmpty ? TextConstants.selectLeaveType : type),
        ),
      ),
    );
  }

  Widget _buildAttachmentField(
    BuildContext context,
    File? file,
    Function(File) onPicked,
  ) {
    return Card(
      child: InkWell(
        onTap: () async {
          final result = await FilePicker.platform.pickFiles();
          if (result != null && result.files.isNotEmpty) {
            onPicked(File(result.files.first.path!));
          }
        },
        child: Container(
          height: 50.h,
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Text(
            file?.path.split('/').last ?? TextConstants.attachmentOptional,
          ),
        ),
      ),
    );
  }
}
