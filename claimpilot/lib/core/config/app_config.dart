/// Application configuration settings.
class AppConfig {
  /// Base API URL of the FastAPI backend.
  /// Defaults to loopback IP 'http://127.0.0.1:8000'.
  /// Can be overridden during compilation via `--dart-define=API_BASE_URL=...`.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://claimpilot-3qo1.onrender.com',
  );

  /// Application name.
  static const String appName = 'ClaimPilot';

  /// Connection timeout for networking.
  static const Duration connectTimeout = Duration(seconds: 30);

  /// Receive timeout for networking.
  static const Duration receiveTimeout = Duration(seconds: 30);
}
