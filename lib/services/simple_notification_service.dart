import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class SimpleNotificationService extends ChangeNotifier {
  static final SimpleNotificationService _instance = SimpleNotificationService._internal();
  factory SimpleNotificationService() => _instance;
  SimpleNotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications = 
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  
  // Getters
  bool get isInitialized => _isInitialized;

  // Initialize notification service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Initialize local notifications only
      await _initializeLocalNotifications();
      
      _isInitialized = true;
      notifyListeners();
      
      if (kDebugMode) {
        print('SimpleNotificationService: Successfully initialized');
      }
    } catch (e) {
      if (kDebugMode) {
        print('SimpleNotificationService: Failed to initialize: $e');
      }
    }
  }

  // Initialize local notifications
  Future<void> _initializeLocalNotifications() async {
    if (kIsWeb) {
      // Web doesn't support local notifications in the same way
      return;
    }

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Windows/Linux initialization
    const LinuxInitializationSettings initializationSettingsLinux =
        LinuxInitializationSettings(
      defaultActionName: 'Open notification',
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
      linux: initializationSettingsLinux,
    );

    try {
      await _localNotifications.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onDidReceiveNotificationResponse,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Local notifications initialization error: $e');
      }
      // Continue anyway for platforms that don't support notifications
    }
  }

  // Handle notification response
  void _onDidReceiveNotificationResponse(NotificationResponse response) {
    if (kDebugMode) {
      print('Notification clicked: ${response.payload}');
    }
    // Handle notification tap
    // You can navigate to specific screens based on payload
  }

  // Show local notification
  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
    int id = 0,
  }) async {
    if (kIsWeb) {
      // For web, show a snackbar instead
      _showWebNotification(title, body);
      return;
    }

    // Check if running on Windows/Desktop
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      // For desktop platforms, show a system notification or debug output
      if (kDebugMode) {
        print('=== DESKTOP NOTIFICATION ===');
        print('Title: $title');
        print('Body: $body');
        print('Payload: $payload');
        print('============================');
      }
      
      try {
        const LinuxNotificationDetails linuxPlatformChannelSpecifics =
            LinuxNotificationDetails();
        
        const NotificationDetails platformChannelSpecifics = NotificationDetails(
          linux: linuxPlatformChannelSpecifics,
        );

        await _localNotifications.show(
          id,
          title,
          body,
          platformChannelSpecifics,
          payload: payload,
        );
      } catch (e) {
        if (kDebugMode) {
          print('Desktop notification error: $e');
          print('Showing notification in console instead.');
        }
      }
      return;
    }

    // Mobile platforms
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'rwanda_traffic_channel',
      'Rwanda Traffic Notifications',
      channelDescription: 'Notifications for Rwanda Traffic Rules App',
      importance: Importance.high,
      priority: Priority.high,
      ticker: 'ticker',
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    try {
      await _localNotifications.show(
        id,
        title,
        body,
        platformChannelSpecifics,
        payload: payload,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Mobile notification error: $e');
      }
    }
  }

  // Web notification (using browser API or fallback)
  void _showWebNotification(String title, String body) {
    if (kDebugMode) {
      print('Web Notification: $title - $body');
    }
    // In a real app, you could use the web Notification API here
  }

  // Schedule a notification (simplified for demo)
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    // For demo purposes, show after a delay
    await Future.delayed(const Duration(seconds: 2));
    await showLocalNotification(
      id: id,
      title: '$title (Scheduled Demo)',
      body: '$body - Originally scheduled for ${scheduledTime.toString()}',
      payload: payload,
    );
  }

  // Cancel a notification
  Future<void> cancelNotification(int id) async {
    if (!kIsWeb) {
      await _localNotifications.cancel(id);
    }
  }

  // Cancel all notifications
  Future<void> cancelAllNotifications() async {
    if (!kIsWeb) {
      await _localNotifications.cancelAll();
    }
  }

  // Get pending notifications
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    if (kIsWeb) return [];
    return await _localNotifications.pendingNotificationRequests();
  }

  // Check if notifications are enabled (simplified)
  Future<bool> areNotificationsEnabled() async {
    if (kIsWeb) {
      // For web, assume true for demo purposes
      return true;
    }
    // For mobile, you could use permission_handler here
    return true;
  }

  // Request notification permissions (simplified)
  Future<bool> requestNotificationPermissions() async {
    if (kIsWeb) {
      return true;
    }
    // In a real app, implement proper permission handling
    return true;
  }

  // Test notification
  Future<void> testNotification() async {
    await showLocalNotification(
      title: 'Test Notification',
      body: 'This is a test notification from Rwanda Traffic App',
      payload: 'test_notification',
    );
  }

  // Schedule daily reminder
  Future<void> scheduleDailyTrafficReminder() async {
    final now = DateTime.now();
    final scheduledTime = DateTime(
      now.year,
      now.month,
      now.day + 1,
      9, // 9 AM
      0,
    );

    await scheduleNotification(
      id: 999,
      title: 'Rwanda Traffic Rules Reminder',
      body: 'Don\'t forget to review today\'s traffic rules!',
      scheduledTime: scheduledTime,
      payload: 'daily_reminder',
    );
  }
}