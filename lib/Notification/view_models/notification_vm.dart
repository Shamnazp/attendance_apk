import 'package:flutter/material.dart';
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Notification/models/notification_model.dart';
import 'package:ziya_attendence_app/Notification/services/notification_service.dart';

class NotificationViewModel extends ChangeNotifier {
  final NotificationService _service;

  NotificationViewModel({required DioClient dioClient})
    : _service = NotificationService(dioClient: dioClient);

  bool _disposed = false;
  bool _isLoading = false;
  String? _error;
  List<NotificationModel> _notifications = [];

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> fetchNotifications() async {
    _isLoading = true;
    _error = null;
    _safeNotify();

    try {
      final result = await _service.fetchNotifications();

      // ✅ FIX: Sort by timestamp (newest first) instead of just reversing
      result.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      _notifications = result;
    } catch (e) {
      _notifications = [];
      _error = e.toString();
    }

    _isLoading = false;
    _safeNotify();
  }

  Future<void> deleteNotification(NotificationModel notification) async {
    final removedIndex = _notifications.indexWhere(
      (n) => n.id == notification.id,
    );
    _notifications.removeWhere((n) => n.id == notification.id);
    _safeNotify();

    try {
      await _service.deleteNotification(notification.id);
    } catch (e) {
      _error = "Delete failed: $e";
      _notifications.insert(removedIndex, notification);
      _safeNotify();
    }
  }

  Future<void> restoreNotification(
    NotificationModel notification,
    int index,
  ) async {
    _notifications.insert(index, notification);
    _safeNotify();

    try {
      await _service.restoreNotification(notification.id);
    } catch (e) {
      _error = "Restore failed: $e";
      _notifications.removeAt(index);
      _safeNotify();
    }
  }
}
