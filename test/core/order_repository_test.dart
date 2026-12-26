import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:vakinha_app/core/exceptions/repository_exception.dart';
import 'package:vakinha_app/core/exceptions/unauthorized_exceptions.dart';
import 'package:vakinha_app/core/rest_client/custom_dio.dart';
import 'package:vakinha_app/dto/order_product_dto.dart';
import 'package:vakinha_app/models/product_model.dart';
import 'package:vakinha_app/repository/order/order_repository_impl.dart';

class _FakeApi implements HttpClientAdapter {
  _FakeApi(this.status);

  final int status;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    return ResponseBody.fromString('{}', status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

final _bag = [
  OrderProductDto(
    productModel: ProductModel(
        id: 7, name: 'X-Burger', description: '', price: 10, image: ''),
    amount: 2,
  ),
];

void main() {
  setUp(() {
    dotenv.loadFromString(envString: 'backend_base_url=http://localhost');
    FlutterSecureStorage.setMockInitialValues(
        {'accessToken': 'access', 'refreshToken': 'refresh'});
  });

  Future<_FakeApi> save(int status) async {
    final api = _FakeApi(status);
    await OrderRepositoryImpl(dio: CustomDio()..httpClientAdapter = api)
        .saveOrder(_bag, 'Rua A, 1');
    return api;
  }

  test('envia o pedido com o token', () async {
    final request = (await save(200)).requests.single;

    expect(request.path, '/orders');
    expect(request.headers['Authorization'], 'Bearer access');
    expect(request.data, {
      'user_id': '#userAuthRef',
      'address': 'Rua A, 1',
      'products': [
        {'id': 7, 'amount': 2}
      ],
    });
  });

  test('sessão encerrada vira UnauthorizedExceptions', () async {
    await expectLater(save(403), throwsA(isA<UnauthorizedExceptions>()));
  });

  test('falha da API vira RepositoryException', () async {
    await expectLater(save(500), throwsA(isA<RepositoryException>()));
  });
}
