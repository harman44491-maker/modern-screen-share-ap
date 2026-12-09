class AppConfig {
  AppConfig._();

  static const signalingUrl = String.fromEnvironment(
    'SIGNALING_URL',
    defaultValue: 'https://your-signaling-server.example',
  );

  static const appName = 'Modren Screen Share AP';
}
