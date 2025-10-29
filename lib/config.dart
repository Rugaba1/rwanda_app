// app_config.dart
abstract class AppConfig {
  String get baseUrl;
  String get environment;
  bool get enableLogging;
}

class DevelopmentConfig implements AppConfig {
  @override
  String get baseUrl => 'http://localhost:3000/api';
  
  @override
  String get environment => 'development';
  
  @override
  bool get enableLogging => true;
}

class StagingConfig implements AppConfig {
  @override
  String get baseUrl => 'https://staging-your-server.com/api';
  
  @override
  String get environment => 'staging';
  
  @override
  bool get enableLogging => true;
}

class ProductionConfig implements AppConfig {
  @override
  String get baseUrl => 'https://your-production-server.com/api';
  
  @override
  String get environment => 'production';
  
  @override
  bool get enableLogging => false;
}

class Config {
  static late AppConfig _config;
  
  static void initialize({AppConfig? config}) {
    _config = config ?? _getDefaultConfig();
  }
  
  static AppConfig _getDefaultConfig() {
    const environment = String.fromEnvironment('APP_ENV', defaultValue: 'development');
    
    switch (environment) {
      case 'production':
        return ProductionConfig();
      case 'staging':
        return StagingConfig();
      case 'development':
      default:
        return DevelopmentConfig();
    }
  }
  
  static String get baseUrl => _config.baseUrl;
  static String get environment => _config.environment;
  static bool get enableLogging => _config.enableLogging;
  
  // API Endpoints
  static String get register => '${_config.baseUrl}/register';
  static String get login => '${_config.baseUrl}/login';
  static String get profile => '${_config.baseUrl}/profile';
  static String get logout => '${_config.baseUrl}/logout';
  
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  static Duration get defaultTimeout => const Duration(seconds: 30);
}