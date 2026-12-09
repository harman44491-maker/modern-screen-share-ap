class AppConfig {
  AppConfig._();

  static const signalingUrl = String.fromEnvironment(
    'SIGNALING_URL',
    defaultValue: '',
  );

  static const appName = 'Modren Screen Share AP';
}
