import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vakinha_app/core/exceptions/repository_exception.dart';
import 'package:vakinha_app/core/exceptions/unauthorized_exceptions.dart';
import 'package:vakinha_app/dto/order_product_dto.dart';
import 'package:vakinha_app/models/order_model.dart';
import 'package:vakinha_app/models/payment_type.dart';
import 'package:vakinha_app/models/product_model.dart';
import 'package:vakinha_app/pages/my_orders/my_orders_controller.dart';
import 'package:vakinha_app/pages/my_orders/my_orders_page.dart';
import 'package:vakinha_app/repository/order/order_repository.dart';
import 'package:vakinha_app/repository/products/products_repository.dart';

class _FakeOrderRepository implements OrderRepository {
  Exception? error;
  List<OrderModel> orders = [];

  @override
  Future<List<OrderModel>> findMyOrders() async =>
      error == null ? orders : throw error!;

  @override
  Future<void> saveOrder(List<OrderProductDto> products, String address,
          PaymentType payment) =>
      throw UnimplementedError();
}

class _FakeProductsRepository implements ProductsRepository {
  @override
  Future<List<ProductModel>> findAllProducts() async => [
        ProductModel(
            id: 1, name: 'X-Tudo', description: '', price: 1, image: ''),
      ];
}

void main() {
  late _FakeOrderRepository repository;

  setUp(() => repository = _FakeOrderRepository());

  Future<void> pumpOrders(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      routes: {
        '/auth/login': (context) => TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('entrar'),
            ),
      },
      home: Provider(
        create: (_) =>
            MyOrdersController(repository, _FakeProductsRepository()),
        child: const MyOrdersPage(),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  final order = OrderModel(id: 5, address: 'Rua A, 1', items: [
    (productId: 1, amount: 2),
    (productId: 99, amount: 1),
  ]);

  testWidgets('mostra os itens, inclusive os que saíram do cardápio',
      (tester) async {
    repository.orders = [order];
    await pumpOrders(tester);

    expect(find.text('Pedido nº 5'), findsOneWidget);
    expect(find.text('2x X-Tudo'), findsOneWidget);
    expect(find.text('1x Lanche fora do cardápio'), findsOneWidget);
    expect(find.text('Entrega em Rua A, 1'), findsOneWidget);
  });

  testWidgets('mostra data, total e pagamento só quando o pedido tem',
      (tester) async {
    repository.orders = [
      OrderModel(
          id: 6,
          address: 'Rua B',
          items: [(productId: 1, amount: 1)],
          createdAt: DateTime(2026, 12, 26, 9, 5),
          total: 1234.5,
          payment: PaymentType.pix),
      order,
    ];
    await pumpOrders(tester);

    expect(find.text('26/12/2026 às 09:05'), findsOneWidget);
    expect(find.textContaining('Total:'), findsOneWidget);
    expect(find.text('Pagamento na entrega: Pix'), findsOneWidget);
    expect(find.textContaining('1.234,50'), findsOneWidget);
  });

  testWidgets('falha permite tentar de novo', (tester) async {
    repository.error = RepositoryException(message: 'falhou');
    await pumpOrders(tester);

    repository.error = null;
    await tester.tap(find.text('Tentar de novo'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Você ainda não fez nenhum pedido.'), findsOneWidget);
  });

  testWidgets('sessão vencida leva ao login e depois carrega', (tester) async {
    repository.error = UnauthorizedExceptions(message: 'expirou');
    await pumpOrders(tester);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));

    repository
      ..error = null
      ..orders = [order];
    await tester.tap(find.text('entrar'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Pedido nº 5'), findsOneWidget);
  });
}
