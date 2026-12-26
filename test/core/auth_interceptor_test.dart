import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:vakinha_app/core/rest_client/custom_dio.dart';

/// Só aceita o token `novo`; a renovação responde com [refreshStatus].
class _FakeApi implements HttpClientAdapter {
  _FakeApi({this.refreshStatus = 200});

  final int? refreshStatus;
  final calls = <String>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    final token = options.headers['Authorization'];
    calls.add('${options.path} $token');
    if (options.path == '/auth/refresh') {
      if (refreshStatus == null) {
        throw DioException.connectionError(
            requestOptions: options, reason: 'sem rede');
      }
      expect(options.data, {'refresh_token': 'refresh'});
      return _json(refreshStatus!,
          {'access_token': 'novo', 'refresh_token': 'refresh-novo'});
    }
    return _json(token == 'Bearer novo' ? 200 : 403, {});
  }

  ResponseBody _json(int status, Map<String, dynamic> body) =>
      ResponseBody.fromString(jsonEncode(body), status, headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      });

  @override
  void close({bool force = false}) {}
}

void main() {
  const storage = FlutterSecureStorage();

  Future<(CustomDio, _FakeApi)> setUpDio(String? token,
      {int? refreshStatus = 200}) async {
    FlutterSecureStorage.setMockInitialValues(
        token == null ? {} : {'accessToken': token, 'refreshToken': 'refresh'});
    final api = _FakeApi(refreshStatus: refreshStatus);
    return (CustomDio()..httpClientAdapter = api, api);
  }

  setUpAll(() =>
      dotenv.loadFromString(envString: 'backend_base_url=http://localhost'));

  test('só envia o token em requisições auth()', () async {
    final (dio, api) = await setUpDio('novo');

    await dio.auth().get('/me');
    await expectLater(dio.unauth().get('/me'), throwsA(isA<DioException>()));

    expect(api.calls, ['/me Bearer novo', '/me null']);
  });

  test('token vencido é renovado e a requisição é repetida', () async {
    final (dio, api) = await setUpDio('vencido');

    final response = await dio.auth().get('/me');

    expect(response.statusCode, 200);
    expect(api.calls,
        ['/me Bearer vencido', '/auth/refresh Bearer vencido', '/me Bearer novo']);
    expect(await storage.read(key: 'accessToken'), 'novo');
    expect(await storage.read(key: 'refreshToken'), 'refresh-novo');
  });

  test('requisições simultâneas renovam o token uma única vez', () async {
    final (dio, api) = await setUpDio('vencido');

    await Future.wait([dio.auth().get('/me'), dio.auth().get('/orders')]);

    expect(api.calls.where((c) => c.startsWith('/auth/refresh')), hasLength(1));
  });

  test('renovação recusada encerra a sessão', () async {
    final (dio, _) = await setUpDio('vencido', refreshStatus: 403);

    await expectLater(dio.auth().get('/me'), throwsA(isA<DioException>()));

    expect(await storage.readAll(), isEmpty);
  });

  test('falha de rede na renovação mantém a sessão', () async {
    final (dio, _) = await setUpDio('vencido', refreshStatus: null);

    await expectLater(dio.auth().get('/me'), throwsA(isA<DioException>()));

    expect(await storage.read(key: 'accessToken'), 'vencido');
  });
}
