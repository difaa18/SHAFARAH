class AppConfig {
  const AppConfig({required this.baseUrl, required this.socketUrl, required this.useMock});
  final String baseUrl;
  final String socketUrl;
  final bool useMock;

  factory AppConfig.fromEnvironment() {
    const base = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:3000');
    const socket = String.fromEnvironment('SOCKET_URL', defaultValue: 'http://10.0.2.2:3000');
    const mock = bool.fromEnvironment('USE_MOCK', defaultValue: false);
    return const AppConfig(baseUrl: base, socketUrl: socket, useMock: mock);
  }
}
