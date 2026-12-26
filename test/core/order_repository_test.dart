import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:vakinha_app/core/exceptions/repository_exception.dart';
import 'package:vakinha_app/core/exceptions/unauthorized_exceptions.dart';
import 'package:vakinha_app/core/rest_client/custom_dio.dart';
import 'package:vakinha_app/dto/order_product_dto.dart';
import 'package:vakinha_app/models/payment_type.dart';
import 'package:vakinha_app/models/product_model.dart';
import 'package:vakinha_app/repository/order/order_repository_impl.dart';

class _FakeApi implements HttpClientAdapter {
  _FakeApi(this.status, [this.bodies = const {}]);

  final int status;
  final Map<String, String> bodies;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    return ResponseBody.fromString(bodies[options.path] ?? '{}', status,
        headers: {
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
        .saveOrder(_bag, 'Rua A, 1', PaymentType.pix);
    return api;
  }

  test('envia o pedido com o token', () async {
    final request = (await save(200)).requests.single;

    expect(request.path, '/orders');
    expect(request.headers['Authorization'], 'Bearer access');
    final createdAt = DateTime.parse(request.data['created_at']);
    expect(createdAt.isUtc, isTrue);
    expect(DateTime.now().difference(createdAt).inMinutes, 0);
    expect(request.data, {
      'user_id': '#userAuthRef',
      'address': 'Rua A, 1',
      'payment': 'pix',
      'created_at': request.data['created_at'],
      'products': [
        {'id': 7, 'amount': 2, 'price': 10}
      ],
    });
  });

  test('lista só os pedidos do usuário, do mais novo ao mais antigo', () async {
    String order(int id, String userId) => '{"id":$id,"user_id":"$userId",'
        '"address":"Rua $id","products":[{"id":7,"amount":2}]}';
    final api = _FakeApi(200, {
      '/me': '{"id":1}',
      '/orders': '[${order(1, '1')},${order(2, '10')},${order(3, '1')}]',
    });

    final orders =
        await OrderRepositoryImpl(dio: CustomDio()..httpClientAdapter = api)
            .findMyOrders();

    expect(orders.map((o) => o.id), [3, 1]);
    expect(orders.first.items.single, (productId: 7, amount: 2));
    expect(api.requests.last.queryParameters, {'user_id': '1'});
  });

  test('lê data e total, e aceita pedidos antigos sem eles', () async {
    final api = _FakeApi(200, {
      '/me': '{"id":1}',
      '/orders': '[{"id":1,"user_id":"1","address":"Rua 1",'
          '"products":[{"id":7,"amount":2}]},'
          '{"id":2,"user_id":"1","address":"Rua 2",'
          '"created_at":"2026-12-26T03:30:00.000Z","payment":"card",'
          '"products":[{"id":7,"amount":2,"price":18.9},'
          '{"id":8,"amount":1,"price":20}]}]',
    });

    final [newest, oldest] =
        await OrderRepositoryImpl(dio: CustomDio()..httpClientAdapter = api)
            .findMyOrders();

    expect(newest.createdAt, DateTime.utc(2026, 12, 26, 3, 30).toLocal());
    expect(newest.total, closeTo(57.8, 0.001));
    expect(oldest.createdAt, isNull);
    expect(oldest.total, isNull);
    expect(newest.payment, PaymentType.card);
    expect(oldest.payment, isNull);
  });

  test('sessão encerrada vira UnauthorizedExceptions', () async {
    await expectLater(save(403), throwsA(isA<UnauthorizedExceptions>()));
  });

  test('falha da API vira RepositoryException', () async {
    await expectLater(save(500), throwsA(isA<RepositoryException>()));
  });
}
