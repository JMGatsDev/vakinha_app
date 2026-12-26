import 'package:equatable/equatable.dart';
import 'package:vakinha_app/models/order_model.dart';

enum MyOrdersStatus { loading, loaded, unauthorized, error }

class MyOrdersState extends Equatable {
  final MyOrdersStatus status;
  final List<OrderModel> orders;

  /// O pedido guarda só o id do produto; o nome vem do cardápio.
  final Map<int, String> productNames;

  const MyOrdersState({
    required this.status,
    this.orders = const [],
    this.productNames = const {},
  });

  @override
  List<Object?> get props => [status, orders, productNames];
}
