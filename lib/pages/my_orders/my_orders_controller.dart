import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:vakinha_app/core/exceptions/unauthorized_exceptions.dart';
import 'package:vakinha_app/pages/my_orders/my_orders_state.dart';
import 'package:vakinha_app/repository/order/order_repository.dart';
import 'package:vakinha_app/repository/products/products_repository.dart';

class MyOrdersController extends Cubit<MyOrdersState> {
  final OrderRepository _orderRepository;
  final ProductsRepository _productsRepository;

  MyOrdersController(this._orderRepository, this._productsRepository)
      : super(const MyOrdersState(status: MyOrdersStatus.loading));

  Future<void> loadOrders() async {
    emit(const MyOrdersState(status: MyOrdersStatus.loading));
    try {
      final orders = await _orderRepository.findMyOrders();
      final products = await _productsRepository.findAllProducts();
      emit(MyOrdersState(
        status: MyOrdersStatus.loaded,
        orders: orders,
        productNames: {
          for (final product in products) product.id: product.name,
        },
      ));
    } on UnauthorizedExceptions {
      emit(const MyOrdersState(status: MyOrdersStatus.unauthorized));
    } catch (e, s) {
      log('Erro ao buscar pedidos', error: e, stackTrace: s);
      emit(const MyOrdersState(status: MyOrdersStatus.error));
    }
  }
}
