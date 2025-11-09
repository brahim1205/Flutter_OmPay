class AppConstants {
  // API URLs
  static const String baseUrl = 'http://localhost:3000';
  static const String authEndpoint = '/auth';
  static const String transactionsEndpoint = '/transactions';
  static const String usersEndpoint = '/users';
  static const String agentsEndpoint = '/agents';

  // App settings
  static const String appName = 'OM Pay';
  static const String appVersion = '1.0.0';

  // Timeouts
  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds

  // Pagination
  static const int defaultPageSize = 20;

  // Validation
  static const int minPasswordLength = 8;
  static const int maxPhoneNumberLength = 15;
  static const int otpLength = 6;

  // Storage keys
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';

  // Transaction types
  static const String transferType = 'transfer';
  static const String paymentType = 'payment';
  static const String rechargeType = 'recharge';
  static const String withdrawalType = 'withdrawal';

  // User roles
  static const String userRole = 'user';
  static const String agentRole = 'agent';
  static const String adminRole = 'admin';
}