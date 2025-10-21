import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Authentication/view_models/login_viewmodel.dart';
import 'package:ziya_attendence_app/Settings_screen/models/terms_conditions_section_model.dart';
import 'package:ziya_attendence_app/Settings_screen/services/terms_conditions_service.dart';
import 'package:ziya_attendence_app/Settings_screen/view_models/terms_conditions_view_model.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Get the LoginViewModel (dependency for DioClient)
    final loginVM = Provider.of<LoginViewModel>(context, listen: false);

    // 2. Instantiate dependencies
    final dioClient = DioClient(loginVM: loginVM);
    final termsService = TermsConditionsService(dioClient);

    return ChangeNotifierProvider(
      // 3. Inject the Service into the ViewModel
      create: (context) => TermsConditionsViewModel(termsService: termsService),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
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
        body: const TermsConditionsBody(),
      ),
    );
  }
}

// --- Body Widget to Consume State ---
class TermsConditionsBody extends StatelessWidget {
  const TermsConditionsBody({super.key});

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
          if (content.isNotEmpty) ...[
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
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TermsConditionsViewModel>(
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
                    onPressed: viewModel.fetchTermsData,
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
              // Dynamically map and display all fetched sections
              ...viewModel.sections
                  .map(
                    (TermsConditionsSection section) =>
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
