// lib/services/about_us_service.dart

import 'package:dio/dio.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/constants/api_endpoints.dart';

class AboutUsService {
  final DioClient _dioClient;

  AboutUsService(this._dioClient);

  // Fetches the raw title and content from the API
  Future<String> fetchRawAboutUsContent() async {
    try {
      final response = await _dioClient.dio.get(ApiEndpoints.getAboutUs);

      final jsonResponse = response.data; // Dio automatically decodes JSON

      if (jsonResponse is Map &&
          jsonResponse['success'] == true &&
          jsonResponse['data'] is List &&
          jsonResponse['data'].isNotEmpty) {
        final data = jsonResponse['data'][0];

        final String title = data['title'] ?? "About Us";
        final String content = data['content'] ?? "";

        if (content.isEmpty) {
          throw DioException(
            requestOptions: response.requestOptions,
            message: 'About Us content is empty.',
          );
        }

        // Return the title and content separated by the delimiter (|)
        return "$title|$content";
      } else {
        final message =
            jsonResponse['message'] ?? 'Failed to retrieve About Us data.';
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
