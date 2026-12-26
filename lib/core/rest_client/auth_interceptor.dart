import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'custom_dio.dart';

/// Envia o access token e, quando ele vence, renova e repete a requisição.
// Enfileirado para que várias requisições vencidas façam uma única renovação.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._dio);

  final CustomDio _dio;
  static const _storage = FlutterSecureStorage();

  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final accessToken = await _storage.read(key: 'accessToken');
    if (accessToken != null) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
      DioException err, ErrorInterceptorHandler handler) async {
    final accessToken = await _storage.read(key: 'accessToken');
    if (err.response?.statusCode != 403 || accessToken == null) {
      return handler.next(err);
    }

    final options = err.requestOptions;
    // Se o token salvo já é outro, uma requisição anterior da fila renovou.
    if (options.headers['Authorization'] == 'Bearer $accessToken') {
      try {
        await _refreshToken(accessToken);
      } on DioException catch (e) {
        // shortcut: todo 403 encerra a sessão; rever se a API passar a usar 403 para falta de permissão.
        if (e.response?.statusCode == 403) {
          await _storage.delete(key: 'accessToken');
          await _storage.delete(key: 'refreshToken');
        }
        return handler.next(e);
      }
    }

    try {
      options.headers['Authorization'] =
          'Bearer ${await _storage.read(key: 'accessToken')}';
      handler.resolve(await _dio.unauth().fetch(options));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Future<void> _refreshToken(String accessToken) async {
    final result = await _dio.unauth().put(
          '/auth/refresh',
          data: {'refresh_token': await _storage.read(key: 'refreshToken')},
          options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
        );
    await _storage.write(
        key: 'accessToken', value: result.data['access_token']);
    await _storage.write(
        key: 'refreshToken', value: result.data['refresh_token']);
  }
}
