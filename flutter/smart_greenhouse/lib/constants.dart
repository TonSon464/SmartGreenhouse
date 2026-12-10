class AppConstants {
  // Default target: the board's setup access point. On first run the phone
  // connects to "SmartGreenhouse-Setup" and the app talks to 192.168.4.1.
  // Override at build time with:
  //   flutter run --dart-define=GREENHOUSE_URL=http://192.168.1.50
  static const String defaultBaseUrl = String.fromEnvironment(
    'GREENHOUSE_URL',
    defaultValue: 'http://192.168.4.1',
  );

  static String baseUrl = defaultBaseUrl;
  static const Duration pollInterval = Duration(seconds: 3);
  static const Duration requestTimeout = Duration(seconds: 4);
}
