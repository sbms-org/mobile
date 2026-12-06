/// Runtime configuration for the SBMS mobile client.
///
/// Nothing secret belongs here. The API base URL is supplied at build time:
/// `flutter run --dart-define=SBMS_API_BASE_URL=http://10.0.2.2:3000/api/v1`.
class AppConfig {
  static const String baseUrl = String.fromEnvironment(
    'SBMS_API_BASE_URL',
    defaultValue: 'https://api.servicebook.bilsul.com/api/v1',
  );

  static const int requestTimeout = 30;

  /// `android` or `ios`, reported to the API as X-Client-Platform.
  static const String platform = String.fromEnvironment(
    'SBMS_CLIENT_PLATFORM',
    defaultValue: 'android',
  );

  static const String appVersion = '2.1.0';
}
