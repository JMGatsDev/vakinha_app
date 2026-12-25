import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'custom_dio.dart';

/// Envia o access token e, quando ele vence, renova e repete a requisição.
// Enfileirado para que várias requisições vencidas façam uma única renovação.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._dio);

  final CustomDio _dio;

  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final sp = await SharedPreferences.getInstance();
    final accessToken = sp.getString('accessToken');
    if (accessToken != null) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
      DioException err, ErrorInterceptorHandler handler) async {
    final sp = await SharedPreferences.getInstance();
    final accessToken = sp.getString('accessToken');
    if (err.response?.statusCode != 403 || accessToken == null) {
      return handler.next(err);
    }

    final options = err.requestOptions;
    // Se o token salvo já é outro, uma requisição anterior da fila renovou.
    if (options.headers['Authorization'] == 'Bearer $accessToken') {
      try {
        await _refreshToken(sp, accessToken);
      } on DioException catch (e) {
        // shortcut: todo 403 encerra a sessão; rever se a API passar a usar 403 para falta de permissão.
        if (e.response?.statusCode == 403) {
          await sp.remove('accessToken');
          await sp.remove('refreshToken');
        }
        return handler.next(err);
      }
    }

    try {
      options.headers['Authorization'] =
          'Bearer ${sp.getString('accessToken')}';
      handler.resolve(await _dio.unauth().fetch(options));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Future<void> _refreshToken(SharedPreferences sp, String accessToken) async {
    final result = await _dio.unauth().put(
          '/auth/refresh',
          data: {'refresh_token': sp.getString('refreshToken')},
          options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
        );
    await sp.setString('accessToken', result.data['access_token']);
    await sp.setString('refreshToken', result.data['refresh_token']);
  }
}
