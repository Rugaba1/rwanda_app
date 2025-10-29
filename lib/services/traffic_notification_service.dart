import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TrafficNotificationService extends ChangeNotifier {
  static final TrafficNotificationService _instance = TrafficNotificationService._internal();
  factory TrafficNotificationService() => _instance;
  TrafficNotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications = 
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  bool _notificationsEnabled = true;
  
  // Getters
  bool get isInitialized => _isInitialized;
  bool get notificationsEnabled => _notificationsEnabled;

  // Initialize notification service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await _loadPreferences();
      await _initializeLocalNotifications();
      
      _isInitialized = true;
      notifyListeners();
      
      if (kDebugMode) {
        print('TrafficNotificationService: Successfully initialized');
      }
    } catch (e) {
      if (kDebugMode) {
        print('TrafficNotificationService: Failed to initialize: $e');
      }
    }
  }

  // Load notification preferences
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
  }

  // Save notification preferences
  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', _notificationsEnabled);
  }

  // Initialize local notifications
  Future<void> _initializeLocalNotifications() async {
    if (kIsWeb) {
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
    }
  }

  // Handle notification response
  void _onDidReceiveNotificationResponse(NotificationResponse response) {
    if (kDebugMode) {
      print('Notification clicked: ${response.payload}');
    }
  }

  // Toggle notifications on/off
  Future<void> toggleNotifications() async {
    _notificationsEnabled = !_notificationsEnabled;
    await _savePreferences();
    notifyListeners();
    
    if (!_notificationsEnabled) {
      await cancelAllNotifications();
    }
  }

  // Show local notification
  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
    int id = 0,
  }) async {
    if (!_notificationsEnabled) return;

    if (kIsWeb) {
      _showWebNotification(title, body);
      return;
    }

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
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

  // Web notification fallback
  void _showWebNotification(String title, String body) {
    if (kDebugMode) {
      print('Web Notification: $title - $body');
    }
  }

  // Cancel all notifications
  Future<void> cancelAllNotifications() async {
    if (!kIsWeb) {
      try {
        await _localNotifications.cancelAll();
      } catch (e) {
        if (kDebugMode) {
          print('Error cancelling notifications: $e');
        }
      }
    }
  }

  // Traffic-specific notification methods

  // Study reminder
  Future<void> sendStudyReminder() async {
    await showLocalNotification(
      id: 100,
      title: 'Rwanda Traffic Study Reminder',
      body: 'Time to review traffic rules! Keep practicing to ace your driving exam.',
      payload: 'study_reminder',
    );
  }

  // Exam preparation reminder
  Future<void> sendExamReminderNotification() async {
    await showLocalNotification(
      id: 101,
      title: 'Exam Preparation',
      body: 'Don\'t forget to practice your driving exam questions today!',
      payload: 'exam_reminder',
    );
  }

  // New traffic rule update
  Future<void> sendTrafficRuleUpdate(String ruleTitle) async {
    await showLocalNotification(
      id: 102,
      title: 'New Traffic Rule Update',
      body: 'Check out the latest update: $ruleTitle',
      payload: 'traffic_update',
    );
  }

  // Practice session completed
  Future<void> sendPracticeCompletedNotification(int score) async {
    String message;
    if (score >= 80) {
      message = 'Excellent work! You scored $score%. You\'re ready for the real exam!';
    } else if (score >= 60) {
      message = 'Good job! You scored $score%. Keep practicing to improve further.';
    } else {
      message = 'You scored $score%. Don\'t give up! More practice will help you improve.';
    }

    await showLocalNotification(
      id: 103,
      title: 'Practice Session Complete',
      body: message,
      payload: 'practice_complete',
    );
  }

  // Motivational notifications
  Future<void> sendMotivationalNotification() async {
    final motivationalMessages = [
      'Every expert was once a beginner. Keep practicing your traffic rules!',
      'Safety first! Your knowledge of traffic rules saves lives.',
      'You\'re one step closer to getting your driver\'s license!',
      'Consistent practice makes perfect. Keep studying!',
      'Knowledge of traffic rules = Safer roads for everyone!',
    ];

    final randomMessage = motivationalMessages[
        DateTime.now().millisecondsSinceEpoch % motivationalMessages.length
    ];

    await showLocalNotification(
      id: 104,
      title: 'Stay Motivated!',
      body: randomMessage,
      payload: 'motivation',
    );
  }

  // Daily tip notification
  Future<void> sendDailyTipNotification() async {
    final tips = [
      'Always check your mirrors before changing lanes.',
      'Maintain a safe following distance - use the 3-second rule.',
      'Come to a complete stop at stop signs, even if no one is around.',
      'Use your turn signals early to let others know your intentions.',
      'Never use your phone while driving unless hands-free.',
      'Check your blind spots before merging or changing lanes.',
      'Adjust your speed according to weather conditions.',
      'Always wear your seatbelt, even for short trips.',
    ];

    final randomTip = tips[DateTime.now().day % tips.length];

    await showLocalNotification(
      id: 105,
      title: 'Daily Traffic Tip',
      body: randomTip,
      payload: 'daily_tip',
    );
  }

  // Schedule recurring notifications (simplified version)
  Future<void> scheduleDailyStudyReminder({int hour = 19, int minute = 0}) async {
    // For demo purposes, we'll show a notification after a short delay
    // In a production app, you'd use proper scheduling
    Timer(const Duration(seconds: 3), () {
      sendStudyReminder();
    });
  }

  // Test notification
  Future<void> testNotification() async {
    await showLocalNotification(
      id: 999,
      title: 'Test Notification',
      body: 'Notifications are working perfectly in your Rwanda Traffic App!',
      payload: 'test',
    );
  }

  // Get notification statistics (for settings screen)
  Future<Map<String, dynamic>> getNotificationStats() async {
    return {
      'enabled': _notificationsEnabled,
      'total_sent': 0, // This would be tracked in a real app
      'last_sent': 'Never', // This would be tracked in a real app
    };
  }
}