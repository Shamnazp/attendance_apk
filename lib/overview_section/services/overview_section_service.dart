import 'package:dio/dio.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Constants/api_endpoints.dart';
import 'package:ziya_attendence_app/Overview_section/models/overview_model.dart';

class OverviewService {
  final DioClient dioClient;

  OverviewService({required this.dioClient});

  Future<OverviewModel?> fetchOverviewCounts() async {
    try {
      final response = await dioClient.dio.get(ApiEndpoints.overviewCounts);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data["success"] == true) {
          final year = DateTime.now().year.toString();
          final month = DateTime.now().month.toString();

          final monthData = data["data"]?[year]?[month];
          if (monthData != null) {
            return OverviewModel.fromJson(monthData);
          } else {
            throw Exception("No data available for this month.");
          }
        } else {
          throw Exception(data["message"] ?? "Failed to fetch overview data.");
        }
      } else {
        throw Exception(
          "Error: ${response.statusCode} - ${response.statusMessage}",
        );
      }
    } on DioError catch (e) {
      throw Exception("Overview API error: ${e.response?.data ?? e.message}");
    } catch (e) {
      throw Exception("Unexpected error: $e");
    }
  }
}
