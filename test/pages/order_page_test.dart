import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vakinha_app/core/exceptions/repository_exception.dart';
import 'package:vakinha_app/core/exceptions/unauthorized_exceptions.dart';
import 'package:vakinha_app/dto/order_product_dto.dart';
import 'package:vakinha_app/models/order_model.dart';
import 'package:vakinha_app/models/payment_type.dart';
import 'package:vakinha_app/models/product_model.dart';
import 'package:vakinha_app/pages/order/order_controller.dart';
import 'package:vakinha_app/pages/order/order_page.dart';
import 'package:vakinha_app/repository/order/order_repository.dart';

class _FakeOrderRepository implements OrderRepository {
  final addresses = <String>[];
  final payments = <PaymentType>[];
  var response = Completer<void>();

  @override
  Future<List<OrderModel>> findMyOrders() async => [];

  @override
  Future<void> saveOrder(
      List<OrderProductDto> products, String address, PaymentType payment) {
    addresses.add(address);
    payments.add(payment);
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
  final changes = <int>[];

  Future<void> pumpOrder(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    repository = _FakeOrderRepository();
    result = null;
    changes.clear();
    await tester.pumpWidget(MaterialApp(
      routes: {'/auth/login': (_) => const Text('tela de login')},
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await Navigator.of(context).push(
            MaterialPageRoute<bool>(
              builder: (_) => Provider(
                create: (_) => OrderController(repository),
                child: OrderPage(
                  bag: [_item('X-Burger', 10, 2), _item('X-Tudo', 5.5, 1)],
                  onChanged: (item) => changes.add(item.amount),
                ),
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
    await tester.tap(find.text('Pix'));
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

    expect(find.text('X-Burger'), findsOneWidget);
    expect(find.textContaining('25,50'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '   ');
    await tester.tap(find.text('Finalizar pedido'));
    await tester.pump();

    expect(find.text('Endereço obrigatório'), findsOneWidget);
    expect(repository.addresses, isEmpty);
  });

  testWidgets('exige a forma de pagamento e a mostra na tela', (tester) async {
    await pumpOrder(tester);
    // Tela baixa: o campo começa escondido atrás da barra.
    tester.view.physicalSize = const Size(1080, 1300);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'Rua A, 1');
    await tester.tap(find.text('Finalizar pedido'));
    await tester.pumpAndSettle();

    expect(find.text('Escolha como pagar'), findsOneWidget);
    expect(repository.addresses, isEmpty);

    await tester.tap(find.text('Dinheiro'));
    await tester.pump();
    expect(find.text('Escolha como pagar'), findsNothing);
    await tester.tap(find.text('Finalizar pedido'));
    await tester.pump();

    expect(repository.payments, [PaymentType.cash]);
  });

  testWidgets('muda quantidades e fecha ao esvaziar a sacola', (tester) async {
    await pumpOrder(tester);

    await tester.tap(find.byTooltip('Aumentar').first);
    await tester.pump();
    expect(find.textContaining('35,50'), findsOneWidget);

    await tester.tap(find.byTooltip('Remover'));
    await tester.pump();
    expect(find.text('X-Tudo'), findsNothing);

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip('Diminuir'));
      await tester.pump();
    }
    await tester.tap(find.byTooltip('Remover'));
    await tester.pumpAndSettle();

    expect(changes, [3, 0, 2, 1, 0]);
    expect(find.text('abrir'), findsOneWidget);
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
    expect(repository.payments, [PaymentType.pix]);
    expect(result, isTrue);
    expect(find.text('abrir'), findsOneWidget);
  });

  testWidgets('falha mantém a tela e o endereço', (tester) async {
    await pumpOrder(tester);
    await send(tester);
    repository.response.completeError(RepositoryException(message: 'falhou'));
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

    final first = controller.saveOrder([], 'Rua A', PaymentType.pix);
    await controller.saveOrder([], 'Rua A', PaymentType.pix);
    repository.response.complete();
    await first;

    expect(repository.addresses, hasLength(1));
  });
}
