class AppConstants {
  // App info
  static const String appName = 'StreamFusion';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Professional mobile streaming platform';

  // API endpoints
  static const String apiVersion = 'v1';
  static const String defaultPageSize = '20';

  // Streaming constants
  static const int defaultVideoBitrate = 6000; // kbps
  static const int defaultAudioBitrate = 160; // kbps
  static const int defaultVideoWidth = 1920;
  static const int defaultVideoHeight = 1080;
  static const int defaultFps = 30;

  // OBS WebSocket constants
  static const int defaultOBSPort = 4455;
  static const Duration obsConnectionTimeout = Duration(seconds: 10);
  static const Duration obsRequestTimeout = Duration(seconds: 5);

  // Cache durations
  static const Duration userCacheDuration = Duration(minutes: 15);
  static const Duration streamCacheDuration = Duration(minutes: 5);
  static const Duration obsScenesCacheDuration = Duration(minutes: 2);
  static const Duration statsCacheDuration = Duration(seconds: 10);

  // Validation rules
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 30;
  static const int maxStreamTitleLength = 100;
  static const int maxStreamDescriptionLength = 500;

  // File upload limits
  static const int maxAvatarSize = 5 * 1024 * 1024; // 5MB
  static const int maxThumbnailSize = 10 * 1024 * 1024; // 10MB
  static const List<String> allowedImageFormats = ['jpg', 'jpeg', 'png', 'webp'];
  static const List<String> allowedVideoFormats = ['mp4', 'mov', 'avi', 'mkv'];

  // Stream settings
  static const int maxStreamDuration = 24 * 60 * 60; // 24 hours in seconds
  static const int maxConcurrentStreams = 3;
  static const int maxViewersPerStream = 10000;

  // Chat constants
  static const int maxChatMessageLength = 500;
  static const int chatRateLimit = 10; // messages per minute
  static const int chatHistoryLimit = 100;

  // Error messages
  static const String genericError = 'Something went wrong. Please try again.';
  static const String networkError = 'Network connection failed. Please check your internet connection.';
  static const String authenticationError = 'Authentication failed. Please login again.';
  static const String authorizationError = 'You don\'t have permission to perform this action.';
  static const String validationError = 'Please check your input and try again.';
  static const String obsConnectionError = 'Failed to connect to OBS. Please check your settings.';
  static const String streamingError = 'Streaming failed. Please check your connection and try again.';

  // Success messages
  static const String loginSuccess = 'Login successful!';
  static const String registrationSuccess = 'Registration successful! Please verify your email.';
  static const String streamStarted = 'Stream started successfully!';
  static const String streamStopped = 'Stream stopped successfully!';
  static const String obsConnected = 'Connected to OBS successfully!';
  static const String settingsSaved = 'Settings saved successfully!';

  // Routes
  static const String loginRoute = '/login';
  static const String registerRoute = '/register';
  static const String homeRoute = '/';
  static const String streamRoute = '/stream';
  static const String obsRoute = '/obs';
  static const String adminRoute = '/admin';

  // Storage keys
  static const String authTokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user';
  static const String settingsKey = 'settings';
  static const String obsConfigKey = 'obs_config';

  // Notification channels
  static const String streamNotificationChannel = 'stream_notifications';
  static const String chatNotificationChannel = 'chat_notifications';
  static const String systemNotificationChannel = 'system_notifications';

  // Analytics events
  static const String loginEvent = 'login';
  static const String streamStartEvent = 'stream_start';
  static const String streamEndEvent = 'stream_end';
  static const String obsConnectEvent = 'obs_connect';
  static const String errorEvent = 'error';
}