import 'package:vakinha_app/dto/order_product_dto.dart';

abstract class OrderRepository {
  Future<void> saveOrder(List<OrderProductDto> products, String address);
}
