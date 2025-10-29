import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/splash_screen.dart';
import 'services/language_service.dart';
import 'services/user_service.dart';
import 'services/traffic_notification_service.dart';
import 'services/auth_service.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Services
  await TrafficNotificationService().initialize();
  await AuthService().initialize();
  
  runApp(const RwandaApp());
}

class RwandaApp extends StatefulWidget {
  const RwandaApp({super.key});

  @override
  State<RwandaApp> createState() => _RwandaAppState();
}

class _RwandaAppState extends State<RwandaApp> {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageService()),
        ChangeNotifierProvider(create: (_) => UserService()),
        ChangeNotifierProvider(create: (_) => TrafficNotificationService()),
        ChangeNotifierProvider(create: (_) => AuthService()),
      ],
      child: MaterialApp(
        title: 'Rwanda Traffic Rules App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
