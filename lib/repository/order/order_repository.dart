import 'package:vakinha_app/dto/order_product_dto.dart';
import 'package:vakinha_app/models/order_model.dart';

abstract class OrderRepository {
  Future<void> saveOrder(List<OrderProductDto> products, String address);

  /// Pedidos do usuário conectado, do mais novo para o mais antigo.
  Future<List<OrderModel>> findMyOrders();
}
