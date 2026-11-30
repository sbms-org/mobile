class AppConstants {
  // App Info
  static const String appName = 'EthioMart';
  static const String appVersion = '1.0.0';
  
  // API Configuration
  static const String baseUrl = 'http://192.168.100.105:5000/api';
  static const String baseUrlProduction = 'https://api.ethiomart.com/api';
  
  // Use this to switch between dev and production
  static const bool isProduction = false;
  static String get apiBaseUrl => isProduction ? baseUrlProduction : baseUrl;
  
  // API Endpoints
  static const String authEndpoint = '/auth';
  static const String usersEndpoint = '/users';
  static const String sellersEndpoint = '/sellers';
  static const String productsEndpoint = '/products';
  static const String categoriesEndpoint = '/categories';
  static const String cartEndpoint = '/cart';
  static const String ordersEndpoint = '/orders';
  static const String paymentsEndpoint = '/payments';
  static const String reviewsEndpoint = '/reviews';
  
  // Chapa Payment Configuration
  static const String chapaPublicKey = 'CHAPUBK_TEST-sTK9QNa1MBvsBipUXiTFg6rb1c7wRIJd';
  static const String chapaSecretKey = 'CHASECK_TEST-iWOLGti88iaY6ooTKzk9LeXt7c8uOuOD';
  static const String chapaEncryptionKey = 'rpCSDdRO9FzSDHiVhYKrXKSg';
  static const String chapaCallbackUrl = 'https://yourdomain.com/callback';
  static const String chapaReturnUrl = 'https://yourdomain.com/success';
  static const String chapaCurrency = 'ETB';
  
  // Chapa Payment Methods
  static const List<String> chapaPaymentMethods = [
    'telebirr',
    'cbebirr',
    'awashbirr',
    'mpesa',
    'ebirr',
    'card',
    'bank_transfer',
  ];
  
  // Storage Keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';
  static const String cartDataKey = 'cart_data';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // Image Upload
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png', 'webp'];
  static const int maxProductImages = 5;
  
  // Validation
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 50;
  static const int minPhoneLength = 10;
  static const int maxPhoneLength = 15;
  
  // Ethiopia Phone Code
  static const String ethiopiaPhoneCode = '+251';
  
  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // Retry Configuration
  static const int maxRetryAttempts = 3;
  static const Duration retryDelay = Duration(seconds: 2);
  
  // Cache Duration
  static const Duration cacheExpiry = Duration(hours: 24);
  
  // Order Status
  static const List<String> orderStatuses = [
    'pending',
    'paid',
    'processing',
    'shipped',
    'delivered',
    'cancelled',
  ];
  
  // Payment Status
  static const List<String> paymentStatuses = [
    'pending',
    'success',
    'failed',
  ];
  
  // User Roles
  static const String customerRole = 'customer';
  static const String sellerRole = 'seller';
  static const String adminRole = 'admin';
  
  // Email for notifications
  static const String financeEmail = 'adaneyohannes11@gmail.com';
  
  // Update / Force Update
  static const String googlePlayUrl =
      'https://play.google.com/store/apps/details?id=com.servicebook.app';
  static const String websiteDownloadUrl =
      'https://github.com/servicebook-org/mobile-releases/releases/latest';

  // Error Messages
  static const String networkError = 'Network error. Please check your connection.';
  static const String serverError = 'Server error. Please try again later.';
  static const String unknownError = 'An unknown error occurred.';
  static const String sessionExpired = 'Session expired. Please login again.';
}