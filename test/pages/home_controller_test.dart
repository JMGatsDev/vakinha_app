import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:vakinha_app/core/exceptions/repository_exception.dart';
import 'package:vakinha_app/dto/order_product_dto.dart';
import 'package:vakinha_app/models/product_model.dart';
import 'package:vakinha_app/pages/home/home_controller.dart';
import 'package:vakinha_app/pages/home/home_state.dart';
import 'package:vakinha_app/repository/products/products_repository.dart';

final _product = ProductModel(
  id: 1,
  name: 'X-Burger',
  description: 'Pão, carne e queijo',
  price: 10.0,
  image: '',
);

class _FakeProductsRepository implements ProductsRepository {
  _FakeProductsRepository({this.fail = false});

  final bool fail;

  @override
  Future<List<ProductModel>> findAllProducts() async {
    if (fail) throw RepositoryException(message: 'falhou');
    return [_product];
  }
}

void main() {
  test('carrega o cardápio', () async {
    final controller = HomeController(_FakeProductsRepository());

    await controller.loadProducts();

    expect(controller.state.status, HomeStateStatus.loaded);
    expect(controller.state.products, [_product]);
  });

  test('informa erro quando a API falha', () async {
    final controller = HomeController(_FakeProductsRepository(fail: true));

    await controller.loadProducts();

    expect(controller.state.status, HomeStateStatus.error);
    expect(controller.state.errorMessage, 'Erro ao buscar Produtos');
  });

  test('adiciona, atualiza e remove item da sacola', () {
    final controller = HomeController(_FakeProductsRepository());
    void setAmount(int amount) => controller.addOrRemoveUpdateBag(
        OrderProductDto(productModel: _product, amount: amount));

    setAmount(1);
    expect(controller.state.shoppingBag.single.totalPrice, 10);

    setAmount(3);
    expect(controller.state.shoppingBag.single.totalPrice, 30);

    setAmount(0);
    expect(controller.state.shoppingBag, isEmpty);
  });

  test('logout apaga os tokens', () async {
    FlutterSecureStorage.setMockInitialValues(
        {'accessToken': 'access', 'refreshToken': 'refresh'});
    final controller = HomeController(_FakeProductsRepository());

    await controller.checkSession();
    expect(controller.state.isLoggedIn, isTrue);

    await controller.logout();
    const storage = FlutterSecureStorage();
    expect(controller.state.isLoggedIn, isFalse);
    expect(await storage.readAll(), isEmpty);
  });
}
