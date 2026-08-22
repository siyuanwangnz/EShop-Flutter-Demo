abstract final class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue:
        'https://7xfl0cgvei.execute-api.ap-southeast-2.amazonaws.com/dev',
  );
}
