// lib/services/privacy_policy_service.dart

import 'package:dio/dio.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/constants/api_endpoints.dart';

class PrivacyPolicyService {
  final DioClient _dioClient;

  // The service now depends on DioClient
  PrivacyPolicyService(this._dioClient);

  // This method performs the API call and returns the policy content string
  Future<String> fetchRawPolicyContent() async {
    try {
      final response = await _dioClient.dio.get(
        ApiEndpoints.getPrivacyPolicy,
        // No need to manually add headers, DioClient interceptors handle the token
      );

      // --- JSON Parsing Logic ---
      final jsonResponse = response.data; // Dio automatically decodes JSON

      // Check for success status and data existence as per your JSON structure
      if (jsonResponse is Map &&
          jsonResponse['success'] == true &&
          jsonResponse['data'] is List &&
          jsonResponse['data'].isNotEmpty) {
        final policyData = jsonResponse['data'][0];

        // Get the required fields
        final String title = policyData['title'] ?? "Privacy Policy";
        final String content = policyData['content'] ?? "";

        if (content.isEmpty) {
          throw DioException(
            requestOptions: response.requestOptions,
            message: 'Policy content is empty.',
          );
        }

        // Return the title and content separated by a known delimiter (|)
        return "$title|$content";
      } else {
        // Handle API success=false or missing data
        final message =
            jsonResponse['message'] ?? 'Failed to retrieve policy data.';
        throw DioException(
          requestOptions: response.requestOptions,
          message: message,
        );
      }
    } on DioException catch (e) {
      // Re-throw DioException to be handled by the ViewModel
      throw Exception('Dio Service Error: ${e.message}');
    } catch (e) {
      // Handle other potential errors (e.g., parsing)
      throw Exception('Service Error: Unknown error: ${e.toString()}');
    }
  }
}
