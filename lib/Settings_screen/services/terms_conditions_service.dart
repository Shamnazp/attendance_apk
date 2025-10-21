// lib/services/terms_conditions_service.dart

import 'package:dio/dio.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/constants/api_endpoints.dart';

class TermsConditionsService {
  final DioClient _dioClient;

  TermsConditionsService(this._dioClient);

  // Fetches the raw title and content from the API
  Future<String> fetchRawTermsContent() async {
    try {
      final response = await _dioClient.dio.get(
        ApiEndpoints.getTermsConditions,
      );

      final jsonResponse = response.data;

      if (jsonResponse is Map &&
          jsonResponse['success'] == true &&
          jsonResponse['data'] is List &&
          jsonResponse['data'].isNotEmpty) {
        final data = jsonResponse['data'][0];

        final String title = data['title'] ?? "Terms & Conditions";
        final String content = data['content'] ?? "";

        if (content.isEmpty) {
          throw DioException(
            requestOptions: response.requestOptions,
            message: 'Terms and Conditions content is empty.',
          );
        }

        // Return the title and content separated by the delimiter (|)
        return "$title|$content";
      } else {
        final message =
            jsonResponse['message'] ??
            'Failed to retrieve Terms & Conditions data.';
        throw DioException(
          requestOptions: response.requestOptions,
          message: message,
        );
      }
    } on DioException catch (e) {
      throw Exception('Dio Service Error: ${e.message}');
    } catch (e) {
      throw Exception('Service Error: Unknown error: ${e.toString()}');
    }
  }
}
