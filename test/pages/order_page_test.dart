import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vakinha_app/core/exceptions/repository_exception.dart';
import 'package:vakinha_app/core/exceptions/unauthorized_exceptions.dart';
import 'package:vakinha_app/dto/order_product_dto.dart';
import 'package:vakinha_app/models/product_model.dart';
import 'package:vakinha_app/pages/order/order_controller.dart';
import 'package:vakinha_app/pages/order/order_page.dart';
import 'package:vakinha_app/repository/order/order_repository.dart';

class _FakeOrderRepository implements OrderRepository {
  final addresses = <String>[];
  var response = Completer<void>();

  @override
  Future<void> saveOrder(List<OrderProductDto> products, String address) {
    addresses.add(address);
    return response.future;
  }
}

OrderProductDto _item(String name, double price, int amount) => OrderProductDto(
      productModel: ProductModel(
          id: 1, name: name, description: '', price: price, image: ''),
      amount: amount,
    );

void main() {
  late _FakeOrderRepository repository;
  Object? result;

  Future<void> pumpOrder(WidgetTester tester) async {
    repository = _FakeOrderRepository();
    result = null;
    await tester.pumpWidget(MaterialApp(
      routes: {'/auth/login': (_) => const Text('tela de login')},
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await Navigator.of(context).push(
            MaterialPageRoute<bool>(
              builder: (_) => Provider(
                create: (_) => OrderController(repository),
                child: OrderPage(
                    bag: [_item('X-Burger', 10, 2), _item('X-Tudo', 5.5, 1)]),
              ),
            ),
          ),
          child: const Text('abrir'),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  Future<void> send(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField), ' Rua A, 1 ');
    await tester.tap(find.text('Finalizar pedido'));
    await tester.pump();
  }

  // O aviso no topo usa timers próprios.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  testWidgets('mostra itens e total, e exige endereço', (tester) async {
    await pumpOrder(tester);

    expect(find.text('2x X-Burger'), findsOneWidget);
    expect(find.textContaining('25,50'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '   ');
    await tester.tap(find.text('Finalizar pedido'));
    await tester.pump();

    expect(find.text('Endereço obrigatório'), findsOneWidget);
    expect(repository.addresses, isEmpty);
  });

  testWidgets('pedido enviado fecha a tela com sucesso', (tester) async {
    await pumpOrder(tester);
    await send(tester);

    // Tocar fora do loader não pode fechá-lo nem fechar a tela depois.
    await tester.tapAt(const Offset(5, 5));
    await tester.pump();
    repository.response.complete();
    await settle(tester);

    expect(repository.addresses, ['Rua A, 1']);
    expect(result, isTrue);
    expect(find.text('abrir'), findsOneWidget);
  });

  testWidgets('falha mantém a tela e o endereço', (tester) async {
    await pumpOrder(tester);
    await send(tester);
    repository.response
        .completeError(RepositoryException(message: 'falhou'));
    await settle(tester);

    expect(find.text('Finalizar pedido'), findsOneWidget);
    expect(find.text(' Rua A, 1 '), findsOneWidget);
  });

  testWidgets('sessão vencida leva ao login', (tester) async {
    await pumpOrder(tester);
    await send(tester);
    repository.response
        .completeError(UnauthorizedExceptions(message: 'expirou'));
    await settle(tester);

    expect(find.text('tela de login'), findsOneWidget);
  });

  test('toque duplo envia um pedido só', () async {
    final repository = _FakeOrderRepository();
    final controller = OrderController(repository);

    final first = controller.saveOrder([], 'Rua A');
    await controller.saveOrder([], 'Rua A');
    repository.response.complete();
    await first;

    expect(repository.addresses, hasLength(1));
  });
}
