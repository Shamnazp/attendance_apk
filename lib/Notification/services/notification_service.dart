import 'package:dio/dio.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Notification/models/notification_model.dart';

class NotificationService {
  final Dio dio;

  NotificationService({required DioClient dioClient}) : dio = dioClient.dio;

  Future<List<NotificationModel>> fetchNotifications() async {
    final response = await dio.get("notification-list/");
    if (response.statusCode == 200) {
      final data = response.data;
      if (data['success'] == true && data['data'] != null) {
        final Map<String, dynamic> notificationData =
            data['data'] as Map<String, dynamic>;

        // List to hold all flattened notifications
        final List<NotificationModel> allNotifications = [];

        // 1. Process "Today" and "Yesterday" (which are lists)
        for (var key in ['Today', 'Yesterday']) {
          if (notificationData.containsKey(key) &&
              notificationData[key] is List) {
            allNotifications.addAll(
              (notificationData[key] as List)
                  .map((e) => NotificationModel.fromJson(e))
                  .toList(),
            );
          }
        }

        // 2. Process "Older" (which is a map of date: list)
        if (notificationData.containsKey('Older') &&
            notificationData['Older'] is Map) {
          final Map<String, dynamic> olderNotifications =
              notificationData['Older'] as Map<String, dynamic>;

          olderNotifications.forEach((date, notificationsList) {
            if (notificationsList is List) {
              allNotifications.addAll(
                notificationsList
                    .map((e) => NotificationModel.fromJson(e))
                    .toList(),
              );
            }
          });
        }

        // Return the combined list of all notifications
        return allNotifications;
      } else {
        throw Exception(data['message'] ?? "No notifications found");
      }
    } else {
      throw Exception("Server error: ${response.statusCode}");
    }
  }

  Future<void> deleteNotification(int id) async {
    final response = await dio.delete("delete-notification/$id/");
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception("Failed to delete notification");
    }
  }

  Future<void> restoreNotification(int id) async {
    final response = await dio.post("undo-notification/$id/");
    if (response.statusCode == 200) {
      final data = response.data;
      if (data['success'] != true) {
        throw Exception(data['message'] ?? "Failed to restore notification");
      }
    } else {
      throw Exception("Server error: ${response.statusCode}");
    }
  }
}
