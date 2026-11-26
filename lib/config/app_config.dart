class AppConfig {
  const AppConfig._();

  static const apiKey = String.fromEnvironment('CAT_API_KEY');
  static const baseUrl = String.fromEnvironment(
    'CAT_API_BASE_URL',
    defaultValue: 'https://api.thecatapi.com/v1',
  );
}
