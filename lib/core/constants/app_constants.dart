class AppConstants {
  // App Info
  static const String appName = 'Smart Vision Journal';
  static const String appVersion = '1.0.0';
  
  // Database
  static const String databaseName = 'smart_vision_journal.db';
  static const int databaseVersion = 1;
  
  // API Endpoints
  static const String geminiApiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent';
  static const String openAiApiUrl = 'https://api.openai.com/v1/chat/completions';
  
  // Cache Keys
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';
  static const String firstLaunchKey = 'first_launch';
  
  // ML Kit Settings
  static const int mlKitConfidenceThreshold = 70;
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 500);
  static const Duration longAnimation = Duration(milliseconds: 800);
  
  // Validation
  static const int minTitleLength = 3;
  static const int maxTitleLength = 100;
  static const int maxContentLength = 5000;
  
  // Image Settings
  static const double maxImageSizeMB = 10.0;
  static const List<String> supportedImageFormats = ['jpg', 'jpeg', 'png'];
}
