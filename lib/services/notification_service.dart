import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skillpath/models/notification.dart';
import 'package:skillpath/services/api_client.dart';

class NotificationService {
  static const String _notificationsKey = 'notifications';
  
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final ApiClient _api = ApiClient.instance();

  Future<List<AppNotification>?> _fetchNotificationsFromServer(String contractorId) async {
    try {
      final response = await _api.get('/notifications', queryParameters: {
        'contractor_profile_id': contractorId,
      });
      final payload = response is Map<String, dynamic>
          ? (response['data'] as List<dynamic>?) ?? []
          : response as List<dynamic>;

      final notifications = payload
          .whereType<Map>()
          .map((item) => AppNotification.fromMap(Map<String, dynamic>.from(item)))
          .toList();
      if (notifications.isNotEmpty) {
        return notifications;
      }
    } catch (error) {
      print('Notification sync failed: $error');
    }
    return null;
  }

  Future<List<AppNotification>> getNotifications(String contractorId) async {
    final serverNotifications = await _fetchNotificationsFromServer(contractorId);
    if (serverNotifications != null) {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = serverNotifications.map((n) => n.toMap()).toList();
      await prefs.setString(_notificationsKey, json.encode(notificationsJson));
      return serverNotifications
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    final prefs = await SharedPreferences.getInstance();
    final notificationsData = prefs.getString(_notificationsKey) ?? '[]';
    final allNotifications = (json.decode(notificationsData) as List)
        .map((n) => AppNotification.fromMap(n))
        .toList();
    
    return allNotifications
        .where((n) => n.contractorId == contractorId)
        .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> addNotification({
    required String contractorId,
    required String title,
    required String message,
  }) async {
    final notification = AppNotification(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      contractorId: contractorId,
      title: title,
      message: message,
      createdAt: DateTime.now(),
    );

    final prefs = await SharedPreferences.getInstance();
    final notificationsData = prefs.getString(_notificationsKey) ?? '[]';
    final notifications = (json.decode(notificationsData) as List)
        .map((n) => AppNotification.fromMap(n))
        .toList();
    
    notifications.add(notification);
    final notificationsJson = notifications.map((n) => n.toMap()).toList();
    await prefs.setString(_notificationsKey, json.encode(notificationsJson));

    try {
      await _api.post('/notifications', body: {
        'contractor_profile_id': contractorId,
        'title': title,
        'body': message,
      });
    } catch (error) {
      print('Failed to push notification to server: $error');
    }
  }

  Future<void> markAsRead(String notificationId) async {
    final prefs = await SharedPreferences.getInstance();
    final notificationsData = prefs.getString(_notificationsKey) ?? '[]';
    final notifications = (json.decode(notificationsData) as List)
        .map((n) => AppNotification.fromMap(n))
        .toList();
    
    final index = notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      notifications[index] = notifications[index].copyWith(isRead: true);
      final notificationsJson = notifications.map((n) => n.toMap()).toList();
      await prefs.setString(_notificationsKey, json.encode(notificationsJson));
      try {
        await _api.post('/notifications/$notificationId/read');
      } catch (error) {
        print('Failed to mark notification as read: $error');
      }
    }
  }

  Future<int> getUnreadCount(String contractorId) async {
    final notifications = await getNotifications(contractorId);
    return notifications.where((n) => !n.isRead).length;
  }
}
