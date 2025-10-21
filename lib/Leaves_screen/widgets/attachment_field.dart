import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ziya_attendence_app/Constants/color_constants.dart';
import 'package:ziya_attendence_app/constants/text_constants.dart';

class AttachmentField extends StatelessWidget {
  final String? fileName;
  final Function(File) onFilePicked;

  const AttachmentField({super.key, this.fileName, required this.onFilePicked});

  Future<void> _pickAttachment(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(type: FileType.any);
    if (result != null && result.files.isNotEmpty) {
      onFilePicked(File(result.files.first.path!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.r)),
      child: InkWell(
        onTap: () => _pickAttachment(context),
        borderRadius: BorderRadius.circular(5.r),
        child: Container(
          height: 50.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              Icon(
                Icons.attach_file,
                color: AppColors.leaveFieldBlack,
                size: 20.sp,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  fileName ?? TextConstants.attachmentOptional,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.leaveFieldBlack,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
