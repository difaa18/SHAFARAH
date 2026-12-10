class ApiConfig {
  // Android emulator: http://10.0.2.2:3000/api ; physical device: use your PC LAN IP.
  static const baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:3000/api');
}
