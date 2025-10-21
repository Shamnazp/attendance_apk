import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Authentication/view_models/login_viewmodel.dart';
import 'package:ziya_attendence_app/Settings_screen/models/policy_section.dart';
import 'package:ziya_attendence_app/Settings_screen/services/privacy_policy_service.dart';
import 'package:ziya_attendence_app/Settings_screen/view_models/privacy_policy_view_model.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Get the LoginViewModel (assuming it's provided higher in the tree)
    // We use listen: false because we only need it to initialize DioClient
    final loginVM = Provider.of<LoginViewModel>(context, listen: false);

    // 2. Instantiate dependencies
    final dioClient = DioClient(loginVM: loginVM);
    final policyService = PrivacyPolicyService(dioClient);

    return ChangeNotifierProvider(
      // 3. Inject the Service into the ViewModel
      create: (context) => PrivacyPolicyViewModel(policyService: policyService),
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
            "Hand Book", // Constant title for the app section
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          centerTitle: true,
        ),
        body: const PrivacyPolicyBody(),
      ),
    );
  }
}

// --- Body Widget to Consume State ---
class PrivacyPolicyBody extends StatelessWidget {
  const PrivacyPolicyBody({super.key});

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
    // Use Consumer to access the ViewModel and rebuild on state changes
    return Consumer<PrivacyPolicyViewModel>(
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
                    onPressed:
                        viewModel
                            .fetchPrivacyPolicy, // Retry logic calls ViewModel
                    child: const Text("Retry"),
                  ),
                ],
              ),
            ),
          );
        }

        // Display the fetched policy data
        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Policy main title from ViewModel
              Text(
                viewModel.policyTitle,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 16.h),

              // Dynamically map and display all fetched sections
              ...viewModel.policySections
                  .map(
                    (PolicySection section) =>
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
