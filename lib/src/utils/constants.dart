class Constants {
  // App Information
  static const String appName = 'Soil Monitor';
  static const String appVersion = '1.0.0';
  
  // Firebase Collections
  static const String farmsCollection = 'farms';
  static const String sensorReadingsCollection = 'sensor_readings';
  static const String usersCollection = 'users';
  static const String alertsCollection = 'alerts';
  
  // Default Farm ID
  static const String defaultFarmId = 'farm_demo';
  
  // Sensor Thresholds
  static const double minTemperature = -10.0;
  static const double maxTemperature = 50.0;
  static const double minHumidity = 0.0;
  static const double maxHumidity = 100.0;
  static const double minPh = 0.0;
  static const double maxPh = 14.0;
  static const double minMoisture = 0.0;
  static const double maxMoisture = 100.0;
  
  // Optimal Ranges
  static const double optimalPhMin = 6.0;
  static const double optimalPhMax = 7.5;
  static const double optimalMoistureMin = 30.0;
  static const double optimalMoistureMax = 70.0;
  static const double optimalTemperatureMin = 15.0;
  static const double optimalTemperatureMax = 30.0;
  
  // API Configuration
  static const String apiBaseUrl = 'https://api.soilmonitor.com/v1';
  static const String firebaseFunctionEndpoint = 'https://us-central1-your-project-id.cloudfunctions.net/api';
  static const Duration apiTimeout = Duration(seconds: 30);
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double cardBorderRadius = 24.0;
  static const double buttonBorderRadius = 16.0;
  static const double inputBorderRadius = 16.0;
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);
  
  // File Export
  static const String csvFileExtension = '.csv';
  static const String pdfFileExtension = '.pdf';
  static const String csvMimeType = 'text/csv';
  static const String pdfMimeType = 'application/pdf';
  
  // Error Messages
  static const String networkErrorMessage = 'Network error. Please check your connection.';
  static const String authErrorMessage = 'Authentication failed. Please try again.';
  static const String dataErrorMessage = 'Failed to load data. Please try again.';
  static const String exportErrorMessage = 'Failed to export data. Please try again.';
  
  // Success Messages
  static const String dataSavedMessage = 'Data saved successfully';
  static const String exportSuccessMessage = 'Data exported successfully';
  static const String authSuccessMessage = 'Authentication successful';
  
  // Validation Messages
  static const String requiredFieldMessage = 'This field is required';
  static const String invalidEmailMessage = 'Please enter a valid email address';
  static const String invalidPasswordMessage = 'Password must be at least 6 characters';
  static const String invalidPhMessage = 'pH must be between 0 and 14';
  static const String invalidTemperatureMessage = 'Temperature must be between -10°C and 50°C';
  static const String invalidHumidityMessage = 'Humidity must be between 0% and 100%';
  static const String invalidMoistureMessage = 'Moisture must be between 0% and 100%';
  
  // Date Formats
  static const String dateFormat = 'yyyy-MM-dd';
  static const String timeFormat = 'HH:mm:ss';
  static const String dateTimeFormat = 'yyyy-MM-dd HH:mm:ss';
  static const String displayDateFormat = 'MMM dd, yyyy';
  static const String displayDateTimeFormat = 'MMM dd, yyyy HH:mm';
  
  // Chart Configuration
  static const int maxChartPoints = 100;
  static const Duration chartAnimationDuration = Duration(milliseconds: 800);
  
  // Notification Settings
  static const String notificationChannelId = 'soil_monitor_notifications';
  static const String notificationChannelName = 'Soil Monitor Notifications';
  static const String notificationChannelDescription = 'Notifications for soil monitoring alerts';
  
  // Storage Keys
  static const String userPreferencesKey = 'user_preferences';
  static const String lastSyncTimeKey = 'last_sync_time';
  static const String offlineDataKey = 'offline_data';
  
  // Feature Flags
  static const bool enableOfflineMode = true;
  static const bool enablePushNotifications = true;
  static const bool enableDataExport = true;
  static const bool enableRecommendations = true;
}
