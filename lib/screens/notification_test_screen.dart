import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/simple_notification_service.dart';

class NotificationTestScreen extends StatefulWidget {
  const NotificationTestScreen({super.key});

  @override
  State<NotificationTestScreen> createState() => _NotificationTestScreenState();
}

class _NotificationTestScreenState extends State<NotificationTestScreen> {
  bool _notificationsEnabled = false;
  String _fcmToken = 'Not available';
  final List<String> _logs = [];

  @override
  void initState() {
    super.initState();
    _checkNotificationStatus();
  }

  Future<void> _checkNotificationStatus() async {
    final notificationService = context.read<SimpleNotificationService>();
    
    final enabled = await notificationService.areNotificationsEnabled();
    
    setState(() {
      _notificationsEnabled = enabled;
      _fcmToken = 'Local notifications only';
    });
    
    _addLog('Notification permissions: ${enabled ? 'Granted' : 'Denied'}');
    _addLog('Service: Local notifications enabled');
  }

  void _addLog(String message) {
    setState(() {
      _logs.insert(0, '${DateTime.now().toString().substring(11, 19)}: $message');
      if (_logs.length > 10) {
        _logs.removeLast();
      }
    });
  }

  Future<void> _requestPermissions() async {
    final notificationService = context.read<SimpleNotificationService>();
    
    _addLog('Requesting notification permissions...');
    final granted = await notificationService.requestNotificationPermissions();
    
    _addLog('Permission request result: ${granted ? 'Granted' : 'Denied'}');
    
    setState(() {
      _notificationsEnabled = granted;
    });
  }

  Future<void> _testLocalNotification() async {
    final notificationService = context.read<SimpleNotificationService>();
    
    _addLog('Sending test local notification...');
    
    await notificationService.showLocalNotification(
      title: 'Test Local Notification',
      body: 'This is a test notification from Rwanda Traffic App',
      payload: 'test_local',
    );
    
    _addLog('Local notification sent successfully!');
  }

  Future<void> _testScheduledNotification() async {
    final notificationService = context.read<SimpleNotificationService>();
    
    final scheduledTime = DateTime.now().add(const Duration(seconds: 2));
    
    _addLog('Scheduling notification for 2 seconds from now...');
    
    await notificationService.scheduleNotification(
      id: 1,
      title: 'Scheduled Test Notification',
      body: 'This notification was scheduled 2 seconds ago!',
      scheduledTime: scheduledTime,
      payload: 'test_scheduled',
    );
    
    _addLog('Notification scheduled successfully!');
  }

  Future<void> _testTrafficReminder() async {
    final notificationService = context.read<SimpleNotificationService>();
    
    _addLog('Setting up daily traffic reminder...');
    
    await notificationService.scheduleDailyTrafficReminder();
    
    _addLog('Daily traffic reminder scheduled!');
  }

  Future<void> _getPendingNotifications() async {
    final notificationService = context.read<SimpleNotificationService>();
    
    final pending = await notificationService.getPendingNotifications();
    
    _addLog('Pending notifications: ${pending.length}');
    
    for (final notification in pending) {
      _addLog('  - ID: ${notification.id}, Title: ${notification.title}');
    }
  }

  Future<void> _cancelAllNotifications() async {
    final notificationService = context.read<SimpleNotificationService>();
    
    _addLog('Cancelling all notifications...');
    
    await notificationService.cancelAllNotifications();
    
    _addLog('All notifications cancelled!');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Test'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Notification Status',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          _notificationsEnabled ? Icons.check_circle : Icons.error,
                          color: _notificationsEnabled ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Permissions: ${_notificationsEnabled ? 'Granted' : 'Denied'}',
                          style: TextStyle(
                            color: _notificationsEnabled ? Colors.green : Colors.red,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.token, color: Colors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Service: $_fcmToken',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Test Buttons
            const Text(
              'Test Functions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Permission Button
            if (!_notificationsEnabled)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _requestPermissions,
                  icon: const Icon(Icons.security),
                  label: const Text('Request Permissions'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            
            const SizedBox(height: 8),
            
            // Test Buttons Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 2.5,
              children: [
                ElevatedButton.icon(
                  onPressed: _notificationsEnabled ? _testLocalNotification : null,
                  icon: const Icon(Icons.notifications_active),
                  label: const Text('Test Local'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _notificationsEnabled ? _testScheduledNotification : null,
                  icon: const Icon(Icons.schedule),
                  label: const Text('Test Scheduled'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _notificationsEnabled ? _testTrafficReminder : null,
                  icon: const Icon(Icons.traffic),
                  label: const Text('Traffic Reminder'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _getPendingNotifications,
                  icon: const Icon(Icons.list),
                  label: const Text('Check Pending'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _cancelAllNotifications,
                icon: const Icon(Icons.clear_all),
                label: const Text('Cancel All Notifications'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            
            const SizedBox(height: 8),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _checkNotificationStatus,
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh Status'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Logs
            const Text(
              'Logs',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 12),
            
            Container(
              height: 200,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: _logs.isEmpty
                  ? const Center(
                      child: Text('No logs yet...'),
                    )
                  : ListView.builder(
                      itemCount: _logs.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            _logs[index],
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}