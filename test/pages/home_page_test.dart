import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vakinha_app/core/exceptions/repository_exception.dart';
import 'package:vakinha_app/core/ui/styles/app_theme.dart';
import 'package:vakinha_app/dto/order_product_dto.dart';
import 'package:vakinha_app/models/product_model.dart';
import 'package:vakinha_app/pages/home/home_controller.dart';
import 'package:vakinha_app/pages/home/home_page.dart';
import 'package:vakinha_app/repository/products/products_repository.dart';

// Cada busca devolve objetos novos, como a API.
ProductModel _product() => ProductModel(
    id: 1,
    name: 'X-Tudo',
    description: 'Pão, dois hambúrgueres, queijo, ovo, bacon e salada',
    price: 32.5,
    image: '');

class _FakeProductsRepository implements ProductsRepository {
  bool fail = false;

  @override
  Future<List<ProductModel>> findAllProducts() async {
    if (fail) throw RepositoryException(message: 'falhou');
    return [_product()];
  }
}

void main() {
  late _FakeProductsRepository repository;
  late HomeController controller;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    repository = _FakeProductsRepository();
    controller = HomeController(repository);
  });

  Future<void> pumpHome(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.themeData,
      home: Provider.value(value: controller, child: const HomePage()),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('falha no cardápio permite tentar de novo', (tester) async {
    repository.fail = true;
    await pumpHome(tester);
    expect(find.textContaining('O cardápio não carregou'), findsOneWidget);

    repository.fail = false;
    await tester.tap(find.text('Tentar de novo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('X-Tudo'), findsOneWidget);
  });

  testWidgets('atualizar o cardápio mantém a sacola sem duplicar',
      (tester) async {
    await pumpHome(tester);
    controller.addOrRemoveUpdateBag(
        OrderProductDto(productModel: _product(), amount: 1));
    await controller.loadProducts();
    controller.addOrRemoveUpdateBag(
        OrderProductDto(productModel: _product(), amount: 2));
    await tester.pump();

    expect(controller.state.shoppingBag, hasLength(1));
    expect(find.text('2 itens'), findsOneWidget);
    expect(find.text('Ver sacola'), findsOneWidget);
  });

  testWidgets('o + da foto adiciona direto, e a busca filtra', (tester) async {
    await pumpHome(tester);

    await tester.tap(find.byTooltip('Adicionar X-Tudo'));
    await tester.pump();
    await tester.tap(find.byTooltip('Adicionar X-Tudo, 1 na sacola'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(controller.state.shoppingBag.single.amount, 2);

    await tester.enterText(find.byType(TextField), 'OVO');
    await tester.pump();
    expect(find.text('X-Tudo'), findsOneWidget);

    for (final search in ['pao', 'PÃO', 'hamburgueres']) {
      await tester.enterText(find.byType(TextField), search);
      await tester.pump();
      expect(find.text('X-Tudo'), findsOneWidget, reason: search);
    }

    await tester.enterText(find.byType(TextField), 'pizza');
    await tester.pump();
    expect(find.text('X-Tudo'), findsNothing);
    expect(find.text('Nenhum lanche com "pizza".'), findsOneWidget);
  });

  testWidgets('cabe em tela pequena com letra grande', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    controller.addOrRemoveUpdateBag(
        OrderProductDto(productModel: _product(), amount: 12));
    await pumpHome(tester);

    expect(tester.takeException(), isNull);
  });
}
