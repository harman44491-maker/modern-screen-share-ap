class AppConfig {
  AppConfig._();

  static const signalingUrl = String.fromEnvironment(
    'SIGNALING_URL',
    defaultValue: 'https://modren-screen-share-signaling.onrender.com',
  );

  static const appName = 'Modren Screen Share AP';
}
