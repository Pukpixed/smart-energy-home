import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    await _requestPermission();
  }

  // เมื่อผู้ใช้กด Notification
  void _onNotificationTap(NotificationResponse response) {
    debugPrint('Notification Click: ${response.payload}');
  }

  // ขอ Permission Notification สำหรับ Android 13+
  Future<void> _requestPermission() async {
    final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
    }
  }

  // แสดง Notification
  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'energy_channel',
      'Smart Energy Notification',
      channelDescription: 'แจ้งเตือนระบบจัดการพลังงานภายในบ้าน',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    final int notificationId =
        DateTime.now().millisecondsSinceEpoch.remainder(100000);

    await _plugin.show(
      id: notificationId,
      title: title,
      body: body,
      notificationDetails: details,
      payload: payload,
    );
  }

  // ยกเลิก Notification ตาม ID
  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(
      id: id,
    );
  }

  // ยกเลิก Notification ทั้งหมด
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}
