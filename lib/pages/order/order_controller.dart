import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:vakinha_app/core/exceptions/unauthorized_exceptions.dart';
import 'package:vakinha_app/dto/order_product_dto.dart';
import 'package:vakinha_app/models/payment_type.dart';
import 'package:vakinha_app/pages/order/order_state.dart';
import 'package:vakinha_app/repository/order/order_repository.dart';

class OrderController extends Cubit<OrderState> {
  final OrderRepository _orderRepository;

  OrderController(this._orderRepository) : super(const OrderState.initial());

  Future<void> saveOrder(List<OrderProductDto> products, String address,
      PaymentType payment) async {
    // Toque duplo não pode gerar dois pedidos.
    if (state.status == OrderStatus.sending) return;
    try {
      emit(state.copyWith(status: OrderStatus.sending));
      await _orderRepository.saveOrder(products, address, payment);
      emit(state.copyWith(status: OrderStatus.success));
    } on UnauthorizedExceptions {
      emit(state.copyWith(status: OrderStatus.unauthorized));
    } catch (e, s) {
      log('Erro ao enviar pedido', error: e, stackTrace: s);
      emit(state.copyWith(status: OrderStatus.error));
    }
  }
}
