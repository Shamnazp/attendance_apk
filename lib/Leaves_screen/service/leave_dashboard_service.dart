import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Constants/api_endpoints.dart';
import 'package:ziya_attendence_app/Leaves_screen/models/leave_dashboard_model.dart';
import 'package:ziya_attendence_app/Leaves_screen/models/leave_status_table_model.dart';

class LeaveDashboardService {
  final DioClient dioClient;

  LeaveDashboardService({required this.dioClient});

  // 🎯 Fetches leave days summary from leavesView/summary
  Future<Map<String, int>> _fetchLeaveDaysSummary() async {
    try {
      final response = await dioClient.dio.get(ApiEndpoints.leavesView);
      if (response.statusCode == 200) {
        final jsonData = response.data;
        final bool isSuccess =
            (jsonData['success'] == true) ||
            (jsonData['Sucess']?.toString().toLowerCase() == "true");

        if (isSuccess && jsonData['summary'] != null) {
          final summary = jsonData['summary'];

          return {
            'total_days_taken': summary['total_leave_taken_year'] ?? 0,
            'approved_days_value': summary['approved_days'] ?? 0,
            'rejected_days_value': summary['rejected_days'] ?? 0,
            'pending_days_value': summary['pending_requests'] ?? 0,
            'not_taken_days': summary['not_taken'] ?? 0,
          };
        }
      }
      return {};
    } catch (e) {
      print("Error fetching leave summary for days: $e");
      return {};
    }
  }

  // 🎯 Combines request counts and leave summary for dashboard cards & bar chart
  Future<LeaveData> fetchLeaveDashboard() async {
    try {
      final cardResponse = await dioClient.dio.get(
        ApiEndpoints.dashboardLeaveCounts,
      );
      final summaryDays = await _fetchLeaveDaysSummary();

      if (cardResponse.statusCode == 200) {
        final cardJsonData = cardResponse.data;

        // Card request counts
        final int approvedRequestCount = cardJsonData['approved_request'] ?? 0;
        final int pendingRequestCount = cardJsonData['pending_request'] ?? 0;
        final int rejectedRequestCount = cardJsonData['rejected_request'] ?? 0;

        // Bar chart / summary days
        final int totalDaysTaken = summaryDays['total_days_taken'] ?? 0;
        final int approvedDaysValue = summaryDays['approved_days_value'] ?? 0;
        final int rejectedDaysValue = summaryDays['rejected_days_value'] ?? 0;
        final int pendingDaysValue = summaryDays['pending_days_value'] ?? 0;
        final int notTakenValue = summaryDays['not_taken_days'] ?? 0;

        final int requestsConsidered =
            approvedRequestCount + rejectedRequestCount;

        if (cardJsonData['success'] == true) {
          return LeaveData(
            totalTaken: totalDaysTaken,
            approvalRate:
                requestsConsidered > 0
                    ? (approvedRequestCount / requestsConsidered) * 100
                    : 0,
            quarterlyLeave: [
              approvedDaysValue,
              rejectedDaysValue,
              pendingDaysValue,
              notTakenValue,
            ],
            totalDaysUsed: totalDaysTaken,
            notTakenLeaves: notTakenValue,
            approvedLeaves: approvedRequestCount,
            rejectedLeaves: rejectedRequestCount,
            pendingRequest: pendingRequestCount,
            teamOnLeave: 0,
            leaveBalance: 0,
            upcomingLeaves: 0,
            nextLeaveDate: "-",
            upcomingStart: null,
            upcomingEnd: null,
            upcomingType: '',
            upcomingStatus: '',
          );
        } else {
          return LeaveData.empty();
        }
      } else {
        throw Exception(
          "Failed to fetch dashboard (card response): ${cardResponse.statusCode}",
        );
      }
    } catch (e) {
      throw Exception("Error fetching dashboard (cards and summary): $e");
    }
  }

  // 🎯 Fetches leave records for the status table
  Future<List<LeaveStatusTableModel>> fetchLeaveRecords() async {
    try {
      final response = await dioClient.dio.get(ApiEndpoints.leavesView);

      if (response.statusCode == 200) {
        final jsonData = response.data;

        final bool isSuccess =
            (jsonData['success'] == true) ||
            (jsonData['Sucess']?.toString().toLowerCase() == "true");

        if (isSuccess && jsonData['data'] != null) {
          final List<dynamic> data = jsonData['data'];

          return data.map<LeaveStatusTableModel>((item) {
            final String? start = item['start_date']?.toString();
            final String? end = item['end_date']?.toString();
            final String? requested = item['requested_date']?.toString();

            return LeaveStatusTableModel(
              requested_date: requested ?? "-",
              leaveType: item['leave_type']?.toString() ?? "-",
              status: item['status']?.toString() ?? "-",
              reason: item['reason']?.toString() ?? "-",
              start_date: start?.isNotEmpty == true ? start : requested,
              end_date: end?.isNotEmpty == true ? end : requested,
            );
          }).toList();
        } else {
          return [];
        }
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Failed to fetch leave records: $e");
    }
  }
}
