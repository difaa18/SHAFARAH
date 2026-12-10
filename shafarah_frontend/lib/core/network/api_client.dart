import 'package:dio/dio.dart';
import 'api_config.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
  }

  late final Dio _dio;
  String? token;

  Future<dynamic> get(String path) async => _send('GET', path);

  Future<dynamic> post(
    String path, [
    Map<String, dynamic> body = const {},
  ]) async => _send('POST', path, body);

  Future<dynamic> put(
    String path, [
    Map<String, dynamic> body = const {},
  ]) async => _send('PUT', path, body);

  Future<dynamic> delete(String path) async => _send('DELETE', path);

  Future<dynamic> _send(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final headers = <String, dynamic>{};
    if (token != null && token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    try {
      final response = await _dio.request<dynamic>(
        path,
        data: body,
        options: Options(
          method: method,
          headers: headers,
        ),
      );

      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      final responseData = error.response?.data;
      final message = responseData is Map
          ? (responseData['message'] ?? 'Permintaan gagal').toString()
          : 'Tidak dapat terhubung ke server. Periksa koneksi Anda.';

      throw ApiException(message, error.response?.statusCode);
    } catch (error) {
      throw ApiException('Terjadi kesalahan: $error');
    }
  }
}
