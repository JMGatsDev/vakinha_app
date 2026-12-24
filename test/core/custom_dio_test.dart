import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vakinha_app/core/rest_client/custom_dio.dart';

class _FakeAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions options,
          Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async =>
      ResponseBody.fromString('{"access_token":"token-secreto"}', 200, headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      });

  @override
  void close({bool force = false}) {}
}

void main() {
  test('log não expõe senha nem tokens', () async {
    dotenv.loadFromString(envString: 'backend_base_url=http://localhost');
    final logs = <String>[];

    await runZoned(
      () => (CustomDio()..httpClientAdapter = _FakeAdapter()).post(
        '/auth',
        data: {'password': 'senha-secreta'},
        options: Options(headers: {'Authorization': 'Bearer token-secreto'}),
      ),
      zoneSpecification:
          ZoneSpecification(print: (_, __, ___, line) => logs.add(line)),
    );

    expect(logs.join('\n'), contains('/auth'));
    expect(logs.join('\n'), isNot(contains('secret')));
  });
}
