import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Authentication/view_models/login_viewmodel.dart';
import 'package:ziya_attendence_app/Settings_screen/services/about_us_service.dart';
import 'package:ziya_attendence_app/Settings_screen/view_models/about_us_view_model.dart';

import '../models/about_us_section_model.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Get the LoginViewModel (dependency for DioClient)
    final loginVM = Provider.of<LoginViewModel>(context, listen: false);

    // 2. Instantiate dependencies
    final dioClient = DioClient(loginVM: loginVM);
    final aboutUsService = AboutUsService(dioClient);

    return ChangeNotifierProvider(
      // 3. Inject the Service into the ViewModel
      create: (context) => AboutUsViewModel(aboutUsService: aboutUsService),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, size: 22.sp, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            "Hand Book",
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          centerTitle: true,
        ),
        body: const AboutUsBody(),
      ),
    );
  }
}

// --- Body Widget to Consume State ---
class AboutUsBody extends StatelessWidget {
  const AboutUsBody({super.key});

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            content,
            style: TextStyle(
              fontSize: 13.sp,
              height: 1.4,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AboutUsViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (viewModel.errorMessage != null) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(32.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    viewModel.errorMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14.sp),
                  ),
                  SizedBox(height: 16.h),
                  ElevatedButton(
                    onPressed: viewModel.fetchAboutUsData,
                    child: const Text("Retry"),
                  ),
                ],
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Policy main title from ViewModel
              Text(
                viewModel.pageTitle,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 16.h),

              ...viewModel.sections
                  .map(
                    (AboutUsSection section) =>
                        _buildSection(section.title, section.content),
                  )
                  .toList(),
            ],
          ),
        );
      },
    );
  }
}
