import 'package:dio/dio.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Authentication/view_models/login_viewmodel.dart';
import 'package:ziya_attendence_app/Constants/api_endpoints.dart';
import 'package:ziya_attendence_app/Holiday_list_screen/models/holiday_model.dart';

class HolidayService {
  final Dio _dio;

  HolidayService({required LoginViewModel loginVM})
    : _dio = DioClient(loginVM: loginVM).dio;

  Future<List<HolidayModel>> fetchHolidays() async {
    try {
      final response = await _dio.get(ApiEndpoints.holidays);
      if (response.statusCode == 200 && response.data["success"] == true) {
        final holidaysData =
            response.data["data"] as Map<String, dynamic>? ?? {};
        final List<HolidayModel> holidays = [];

        holidaysData.forEach((month, holidayList) {
          for (var h in holidayList) {
            holidays.add(HolidayModel.fromJson(h));
          }
        });

        return holidays;
      } else {
        throw Exception(response.data["message"] ?? "Fetch failed");
      }
    } on DioException catch (e) {
      throw Exception(e.message ?? "Fetch failed");
    }
  }
}
