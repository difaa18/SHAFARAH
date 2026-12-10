import 'package:dio/dio.dart';
import '../core/app_config.dart';
import 'secure_token_store.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.code});
  final String message;
  final int? statusCode;
  final String? code;
  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({required this.config, required this.tokenStore}) {
    dio = Dio(BaseOptions(baseUrl: config.baseUrl, connectTimeout: const Duration(seconds: 12), receiveTimeout: const Duration(seconds: 15), headers: {'Content-Type': 'application/json'}));
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await tokenStore.access();
        if (token != null && token.isNotEmpty && options.extra['skipAuth'] != true) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    ));
  }
  late final Dio dio;
  final AppConfig config;
  final SecureTokenStore tokenStore;

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) => _run(() => dio.get(path, queryParameters: query));
  Future<dynamic> post(String path, {Object? data}) => _run(() => dio.post(path, data: data));
  Future<dynamic> put(String path, {Object? data}) => _run(() => dio.put(path, data: data));
  Future<dynamic> delete(String path) => _run(() => dio.delete(path));

  Future<dynamic> _run(Future<Response<dynamic>> Function() request) async {
    try {
      final res = await request();
      return res.data['data'] ?? res.data;
    } on DioException catch (e) {
      final body = e.response?.data;
      final message = body is Map ? (body['message'] ?? body['error']?['message']) : null;
      throw ApiException(message?.toString() ?? (e.response == null ? 'Tidak dapat terhubung ke server. Periksa koneksi Anda.' : 'Permintaan gagal (${e.response?.statusCode}).'), statusCode: e.response?.statusCode);
    }
  }
}
